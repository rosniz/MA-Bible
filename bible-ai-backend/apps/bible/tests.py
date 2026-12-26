from django.core.management import call_command
from django.test import TestCase
from rest_framework.test import APIClient, APITestCase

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


class AnnotationSyncTests(TestCase):
    """Surlignages, notes et favoris partagés entre deux appareils du même compte."""

    url = '/api/v1/bible/annotations/sync/'

    def setUp(self):
        from apps.users.models import User
        self.user = User.objects.create_user(email='sync@example.com', password='Synchro-Mot-42', first_name='Ana')
        self.phone = APIClient()
        self.phone.force_authenticate(self.user)
        self.tablet = APIClient()
        self.tablet.force_authenticate(self.user)

    def _sync(self, client, since=None, changes=()):
        r = client.post(self.url, {'since': since, 'changes': list(changes)}, format='json')
        self.assertEqual(r.status_code, 200, r.content)
        return r.data

    @staticmethod
    def _change(kind, verse, value='', deleted=False, at=1000):
        return {'kind': kind, 'book_id': 43, 'chapter': 3, 'verse': verse, 'value': value,
                'deleted': deleted, 'changed_at': at}

    def test_changes_reach_other_device(self):
        first = self._sync(self.tablet)
        self._sync(self.phone, changes=[
            self._change('highlight', 16, 'gold'), self._change('note', 16, 'Dieu a tant aimé'),
            self._change('favorite', 16, 'ignoré'),
        ])
        got = self._sync(self.tablet, since=first['cursor'])
        items = {(i['kind'], i['verse']): i for i in got['items']}
        self.assertEqual(items[('highlight', 16)]['value'], 'gold')
        self.assertEqual(items[('note', 16)]['value'], 'Dieu a tant aimé')
        self.assertEqual(items[('favorite', 16)]['value'], '')

    def test_deletion_propagates_and_first_sync_skips_deleted(self):
        self._sync(self.phone, changes=[self._change('favorite', 1, at=1000)])
        cursor = self._sync(self.tablet)['cursor']
        self._sync(self.phone, changes=[self._change('favorite', 1, deleted=True, at=2000)])
        got = self._sync(self.tablet, since=cursor)
        self.assertTrue(got['items'][0]['deleted'])
        self.assertEqual(self._sync(self.tablet)['items'], [])

    def test_latest_change_wins(self):
        self._sync(self.phone, changes=[self._change('note', 2, 'récent', at=3000)])
        self._sync(self.tablet, changes=[self._change('note', 2, 'ancien', at=2000)])
        got = self._sync(self.tablet)
        self.assertEqual(got['items'][0]['value'], 'récent')

    def test_users_are_isolated(self):
        from apps.users.models import User
        other = APIClient()
        other.force_authenticate(User.objects.create_user(email='o@example.com', password='Autre-Mot-42', first_name='O'))
        self._sync(self.phone, changes=[self._change('note', 3, 'privé')])
        self.assertEqual(self._sync(other)['items'], [])

    def test_requires_auth_and_validates(self):
        self.assertEqual(APIClient().post(self.url, {}, format='json').status_code, 401)
        r = self.phone.post(self.url, {'changes': [self._change('bookmark', 1)]}, format='json')
        self.assertEqual(r.status_code, 400)


class ReadChapterSyncTests(APITestCase):
    def test_chapitre_lu_partage_entre_appareils(self):
        from django.contrib.auth import get_user_model
        user = get_user_model().objects.create_user(email='lu@example.com', password='Secret-123!', first_name='L')
        self.client.force_authenticate(user)
        url = '/api/v1/bible/annotations/sync/'
        change = {'kind': 'read', 'book_id': 43, 'chapter': 3, 'verse': 1, 'value': 'x', 'changed_at': 10}
        res = self.client.post(url, {'since': None, 'changes': [change]}, format='json')
        self.assertEqual(res.status_code, 200)
        items = res.data['items']
        self.assertEqual(len(items), 1)
        self.assertEqual(items[0]['kind'], 'read')
        self.assertEqual(items[0]['value'], '')
