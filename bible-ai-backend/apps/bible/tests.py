from django.core.management import call_command
from django.test import TestCase
from rest_framework.test import APIClient

from apps.bible.models import Book, Verse


class LoadBibleDataTests(TestCase):
    """Le chargement du JSON produit les 66 livres avec leurs noms français."""

    @classmethod
    def setUpTestData(cls):
        call_command('load_bible_data', stdout=open('/dev/null', 'w'))

    def test_counts(self):
        self.assertEqual(Book.objects.count(), 66)
        self.assertEqual(Book.objects.filter(testament='OT').count(), 39)
        self.assertEqual(Verse.objects.count(), 30975)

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
