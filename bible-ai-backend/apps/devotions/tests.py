import datetime
from unittest.mock import patch

from django.core.cache import cache
from django.test import TestCase
from django.utils import timezone
from rest_framework.test import APIClient

from apps.bible.models import Book, Chapter, Verse

from . import services
from .models import Devotion

MORNING = {
    'title': 'Un jour confié', 'adoration': 'Seigneur, tu es saint.',
    'verse': {'book': 20, 'chapter': 3, 'verse_start': 5, 'verse_end': 6},
    'meditation': 'Une méditation.', 'prayer': 'Seigneur, je te confie ce jour. Amen.',
    'declaration': 'Je marche avec Dieu.',
}
EVENING = {
    'title': 'Dans ta paix', 'adoration': 'Seigneur, tu es là.', 'gratitude': 'Merci pour ce jour.',
    'examen': ['Où as-tu vu Dieu ?', 'Que veux-tu déposer ?'],
    'verse': {'book': 20, 'chapter': 3, 'verse_start': 5, 'verse_end': 9},
    'prayer': 'Je remets ma nuit. Amen.', 'blessing': 'Dors en paix.',
}


class DevotionTests(TestCase):
    @classmethod
    def setUpTestData(cls):
        book = Book.objects.create(order=20, name='Proverbes', testament='OT', abbreviation='Pr', chapter_count=31)
        chapter = Chapter.objects.create(book=book, number=3, verse_count=35)
        for n in range(1, 12):
            Verse.objects.create(chapter=chapter, number=n, text=f'Verset {n}.')

    def setUp(self):
        cache.clear()
        self.client = APIClient()
        self.monday = datetime.date(2026, 12, 28)

    def test_theme_du_jour(self):
        self.assertEqual(services.theme_for('morning', self.monday)[0]['fr'], 'Confier sa semaine à Dieu')
        self.assertEqual(services.theme_for('evening', self.monday + datetime.timedelta(days=6))[0]['fr'],
                         'Le repos en Dieu')
        self.assertIn('Confier sa semaine', services.build_prompt('morning', self.monday, 'fr', 'full'))
        self.assertIn('280 à 350', services.build_prompt('morning', self.monday, 'fr', 'short'))

    @patch('apps.devotions.services.call_model', return_value=MORNING)
    def test_genere_une_fois_et_lit_le_verset_en_base(self, model):
        d = services.get_or_create(self.monday, 'morning', 'fr', 'full')
        again = services.get_or_create(self.monday, 'morning', 'fr', 'full')
        self.assertEqual(d.pk, again.pk)
        self.assertEqual(model.call_count, 1)
        self.assertEqual(d.content['verse']['text'], 'Verset 5. Verset 6.')
        self.assertEqual(d.content['theme'], 'Confier sa semaine à Dieu')

    @patch('apps.devotions.services.call_model', return_value=EVENING)
    def test_soir_au_plus_quatre_versets_et_lecture(self, model):
        d = services.get_or_create(self.monday, 'evening', 'fr', 'short')
        self.assertEqual(d.content['verse']['verse_end'], 8)
        keys = [k for k, _ in services.script(d)]
        self.assertEqual(keys, ['adoration', 'gratitude', 'examen', 'verse', 'prayer', 'blessing'])

    @patch('apps.devotions.services.call_model', side_effect=RuntimeError('quota'))
    def test_secours_puis_regeneration(self, model):
        d = services.get_or_create(self.monday, 'morning', 'fr', 'full')
        self.assertTrue(d.is_fallback)
        self.assertEqual(d.content['verse']['text'], 'Verset 5. Verset 6.')
        model.side_effect, model.return_value = None, MORNING
        d = services.get_or_create(self.monday, 'morning', 'fr', 'full')
        self.assertFalse(d.is_fallback)
        self.assertEqual(Devotion.objects.count(), 1)

    @patch('apps.devotions.services.call_model', return_value=MORNING)
    def test_api_sans_compte_et_dates_limitees(self, model):
        today = timezone.localdate()
        res = self.client.get('/api/v1/devotions/', {'slot': 'morning', 'date': today.isoformat()})
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.data['title'], 'Un jour confié')
        far = today + datetime.timedelta(days=5)
        res = self.client.get('/api/v1/devotions/', {'slot': 'morning', 'date': far.isoformat()})
        self.assertEqual(res.status_code, 400)
        res = self.client.get('/api/v1/devotions/', {'slot': 'midi'})
        self.assertEqual(res.status_code, 400)

    @patch('apps.combats.voice.synthesize', return_value=b'\x00\x00' * 12000)
    @patch('apps.devotions.services.call_model', return_value=MORNING)
    def test_audio(self, model, synth):
        res = self.client.get('/api/v1/devotions/audio/', {'slot': 'morning', 'voice': 'male'})
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res['Content-Type'], 'audio/mpeg')
        self.assertIn('"part":"prayer"', res['X-Prayer-Parts'])
        calls = synth.call_count
        self.client.get('/api/v1/devotions/audio/', {'slot': 'morning', 'voice': 'male'})
        self.assertEqual(synth.call_count, calls)  # gardé en base
