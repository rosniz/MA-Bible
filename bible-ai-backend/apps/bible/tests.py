from django.core.management import call_command
from django.test import TestCase
from rest_framework.test import APIClient

from apps.bible.models import Book, Verse


class LoadBibleDataTests(TestCase):
    """Le chargement de la Segond 1910 produit les 66 livres avec leurs noms français."""

    @classmethod
    def setUpTestData(cls):
        call_command('load_bible_data', stdout=open('/dev/null', 'w'))

    def test_counts(self):
        self.assertEqual(Book.objects.count(), 66)
        self.assertEqual(Book.objects.filter(testament='OT').count(), 39)
        self.assertEqual(Verse.objects.filter(version='LSG1910').count(), 31170)
        self.assertEqual(Verse.objects.filter(version='WEB').count(), 31103)
        # Segond 1910 : « le monde », et les titres des Psaumes comptent comme verset 1.
        jn316 = Verse.objects.get(chapter__book__order=43, chapter__number=3, number=16, version='LSG1910')
        self.assertIn('tant aimé le monde', jn316.text)
        ps46 = Verse.objects.get(chapter__book__order=19, chapter__number=46, number=2, version='LSG1910')
        self.assertTrue(ps46.text.startswith('Dieu est pour nous un refuge'))

    def test_retired_version_is_replaced(self):
        Verse.objects.filter(version='LSG1910').update(version='APEE')
        call_command('load_bible_data', stdout=open('/dev/null', 'w'))
        self.assertEqual(set(Verse.objects.values_list('version', flat=True)), {'LSG1910', 'WEB'})
        self.assertEqual(Verse.objects.filter(version='LSG1910').count(), 31170)
        self.assertEqual(Book.objects.count(), 66)

    def test_second_run_loads_nothing(self):
        before = Verse.objects.order_by('id').values_list('id', flat=True).first()
        call_command('load_bible_data', stdout=open('/dev/null', 'w'))
        self.assertEqual(Verse.objects.order_by('id').values_list('id', flat=True).first(), before)

    def test_resolve_verse_by_language(self):
        from apps.combats.services import resolve_verse
        fr = resolve_verse(43, 3, 16, language='fr')
        en = resolve_verse(43, 3, 16, language='en')
        self.assertEqual(fr['reference'], 'Jean 3:16')
        self.assertEqual(en['reference'], 'John 3:16')
        self.assertIn('so loved the world', en['text'])

    def test_api_version_parameter(self):
        client = APIClient()
        r = client.get('/api/v1/bible/verses/search/', {'q': 'so loved the world', 'lang': 'en'})
        self.assertGreaterEqual(r.data['count'], 1)
        self.assertEqual({v['version'] for v in r.data['results']}, {'WEB'})
        r = client.get('/api/v1/bible/verses/search/', {'q': 'tant aimé le monde'})
        self.assertEqual({v['version'] for v in r.data['results']}, {'LSG1910'})

    def test_french_book_names(self):
        names = dict(Book.objects.values_list('order', 'name'))
        self.assertEqual(names[4], 'Nombres')
        self.assertEqual(names[7], 'Juges')
        self.assertEqual(names[32], 'Jonas')
        self.assertEqual(names[43], 'Jean')
        self.assertEqual(names[65], 'Jude')
        # Aucun livre ne doit garder un code brut (ex. "1KGS", "MK").
        for name in names.values():
            self.assertFalse(name.isupper(), f'Nom non traduit : {name}')

    def test_books_endpoint_is_public(self):
        response = APIClient().get('/api/v1/bible/books/')
        self.assertEqual(response.status_code, 200)
