import json
from unittest.mock import patch

from rest_framework.test import APITestCase

from apps.bible.models import Book, Chapter, Verse
from apps.users.models import User

from .models import PrayerAudio
from .tests import model_reply

BASE = '/api/v1/combats/'
HALF_SECOND = b'\x01\x00' * 12000  # 0,5 s de PCM 24 kHz


class PrayerVoiceTests(APITestCase):
    @classmethod
    def setUpTestData(cls):
        josue = Book.objects.create(name='Josué', testament='OT', order=6, abbreviation='jos',
                                    chapter_count=24)
        ch6 = Chapter.objects.create(book=josue, number=6, verse_count=27)
        Verse.objects.create(chapter=ch6, number=20, text='Le peuple poussa des cris.')
        cls.user = User.objects.create_user(email='v@example.com', password='x', first_name='V')

    def setUp(self):
        self.client.force_authenticate(self.user)
        with patch('apps.combats.services.call_model', return_value=model_reply()):
            self.cid = self.client.post(BASE, {'category': 'altars', 'title': 'Mon combat',
                                               'duration_days': 7}, format='json').data['id']
            self.client.get(f'{BASE}{self.cid}/days/1/')

    @patch('apps.combats.voice.synthesize', return_value=HALF_SECOND)
    def test_audio_generated_once_with_timeline(self, synth):
        r = self.client.get(f'{BASE}{self.cid}/days/1/audio/')
        self.assertEqual(r.status_code, 200, r.content[:200])
        self.assertEqual(r['Content-Type'], 'audio/mpeg')
        self.assertTrue(r.content[:3] == b'ID3' or r.content[0] == 0xFF)  # en-tête MP3
        parts = json.loads(r['X-Prayer-Parts'])
        keys = [p['part'] for p in parts]
        self.assertEqual(keys, ['intro', 'verse', 'praise', 'repentance', 'proclamation',
                                'warfare', 'thanksgiving', 'declaration'])
        # 8 parties de 0,5 s séparées par 7 silences de 2,5 s.
        self.assertEqual(int(r['X-Prayer-Duration-Ms']), 8 * 500 + 7 * 2500)
        self.assertEqual(parts[1]['start_ms'], 500 + 2500)
        self.assertEqual(synth.call_count, 8)
        self.assertIn('Le peuple poussa des cris.', synth.call_args_list[1][0][0])

        self.client.get(f'{BASE}{self.cid}/days/1/audio/')
        self.assertEqual(synth.call_count, 8)  # gardé en base

    @patch('apps.combats.voice.synthesize', return_value=HALF_SECOND)
    def test_voices_are_separate(self, synth):
        self.client.get(f'{BASE}{self.cid}/days/1/audio/?voice=male')
        self.client.get(f'{BASE}{self.cid}/days/1/audio/')
        self.assertEqual(PrayerAudio.objects.count(), 2)
        self.assertEqual(synth.call_args_list[0][0][1], 'male')

    @patch('apps.combats.voice.synthesize', side_effect=RuntimeError('quota'))
    def test_unavailable(self, _):
        r = self.client.get(f'{BASE}{self.cid}/days/1/audio/')
        self.assertEqual(r.status_code, 503)
        self.assertEqual(PrayerAudio.objects.count(), 0)

    def test_day_must_be_opened(self):
        with patch('apps.combats.services.call_model', return_value=model_reply()):
            cid = self.client.post(BASE, {'category': 'healing', 'title': 'Autre',
                                          'duration_days': 7}, format='json').data['id']
        self.assertEqual(self.client.get(f'{BASE}{cid}/days/1/audio/').status_code, 400)


class ChunkTests(APITestCase):
    """Le format long est découpé en morceaux de phrases entières."""

    def test_long_text_split_on_sentences(self):
        from apps.combats.voice import chunks
        sentence = 'Seigneur, je te loue pour ta fidélité envers moi chaque jour.'
        text = ' '.join([sentence] * 40)  # ~440 mots
        pieces = chunks(text, max_words=120)
        self.assertGreater(len(pieces), 3)
        self.assertTrue(all(len(p.split()) <= 120 for p in pieces))
        self.assertEqual(' '.join(pieces), text)
        self.assertTrue(all(p.endswith('.') for p in pieces))

    def test_short_text_kept_whole(self):
        from apps.combats.voice import chunks
        self.assertEqual(chunks('Amen.'), ['Amen.'])
