from datetime import timedelta
from unittest.mock import patch

from django.utils import timezone
from rest_framework.test import APITestCase

from apps.bible.models import Book, Chapter, Verse
from apps.users.models import User

from .models import Combat
from .serializers import streak

BASE = '/api/v1/combats/'


def model_reply(book=6, chapter=6, start=20, end=20, **extra):
    return {
        'theme': 'La muraille tombe',
        'verse': {'book': book, 'chapter': chapter, 'verse_start': start, 'verse_end': end},
        'meditation': 'Dieu agit au bon moment.',
        'prayer': {p: f'{p} texte' for p in
                   ('praise', 'repentance', 'proclamation', 'warfare', 'thanksgiving')},
        'declaration': 'Dieu combat pour moi.',
        'action': 'Marcher en silence.',
        **extra,
    }


class CombatApiTests(APITestCase):
    @classmethod
    def setUpTestData(cls):
        josue = Book.objects.create(name='Josué', testament='OT', order=6,
                                    abbreviation='jos', chapter_count=24)
        ch6 = Chapter.objects.create(book=josue, number=6, verse_count=27)
        for n in range(18, 23):
            Verse.objects.create(chapter=ch6, number=n, text=f'Josué 6 verset {n}.')
        cls.user = User.objects.create_user(email='a@example.com', password='x',
                                            first_name='A')
        cls.other = User.objects.create_user(email='b@example.com', password='x',
                                             first_name='B')

    def setUp(self):
        self.client.force_authenticate(self.user)

    def create(self, **kw):
        data = {'category': 'altars', 'title': 'Briser l\'autel familial',
                'intention': 'Libérer ma famille', 'duration_days': 7, **kw}
        return self.client.post(BASE, data, format='json')

    # --- Création et liste --------------------------------------------------

    def test_requires_auth(self):
        self.client.force_authenticate(None)
        self.assertEqual(self.client.get(BASE).status_code, 401)
        self.assertEqual(self.client.get(BASE + 'categories/').status_code, 200)

    def test_create_and_list(self):
        r = self.create()
        self.assertEqual(r.status_code, 201, r.content)
        self.assertEqual(r.data['current_day'], 1)
        self.assertEqual(len(r.data['days']), 7)
        self.assertTrue(r.data['days'][0]['available'])
        self.assertFalse(r.data['days'][1]['available'])
        self.assertEqual(len(self.client.get(BASE).data), 1)

    def test_max_three_active(self):
        for _ in range(3):
            self.assertEqual(self.create().status_code, 201)
        self.assertEqual(self.create().status_code, 400)

    def test_invalid_duration(self):
        self.assertEqual(self.create(duration_days=10).status_code, 400)

    def test_verse_of_the_day(self):
        url = BASE + 'verse-of-the-day/'
        self.assertEqual(self.client.get(url).status_code, 204)  # pas de combat
        cid = self.create().data['id']
        r = self.client.get(url)  # jour pas encore ouvert : verset d'ancrage (Jéricho en secours)
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(r.data['source'], 'anchor')
        self.assertEqual(r.data['combat']['id'], cid)
        self.assertEqual(r.data['verse']['book_id'], 6)
        with patch('apps.combats.services.call_model', return_value=model_reply(start=18, end=19)):
            self.client.get(f'{BASE}{cid}/days/1/')
        r = self.client.get(url)  # jour ouvert : son verset
        self.assertEqual(r.data['source'], 'day')
        self.assertEqual((r.data['verse']['verse_start'], r.data['verse']['verse_end']), (18, 19))
        self.client.force_authenticate(self.other)
        self.assertEqual(self.client.get(url).status_code, 204)

    def test_other_user_cannot_see(self):
        cid = self.create().data['id']
        self.client.force_authenticate(self.other)
        self.assertEqual(self.client.get(f'{BASE}{cid}/').status_code, 404)

    def test_extend_only(self):
        cid = self.create().data['id']
        self.assertEqual(self.client.patch(f'{BASE}{cid}/', {'duration_days': 21},
                                           format='json').status_code, 200)
        self.assertEqual(self.client.patch(f'{BASE}{cid}/', {'duration_days': 7},
                                           format='json').status_code, 400)

    # --- Contenu du jour ----------------------------------------------------

    @patch('apps.combats.services.call_model')
    def test_day_generated_once_with_real_verse(self, call):
        call.return_value = model_reply(start=20, end=21)
        cid = self.create().data['id']
        r = self.client.get(f'{BASE}{cid}/days/1/')
        self.assertEqual(r.status_code, 200, r.content)
        verse = r.data['content']['verse']
        self.assertEqual(verse['reference'], 'Josué 6:20-21')
        self.assertEqual(verse['text'], 'Josué 6 verset 20. Josué 6 verset 21.')
        self.assertFalse(r.data['is_fallback'])
        self.client.get(f'{BASE}{cid}/days/1/')
        self.assertEqual(call.call_count, 1)  # mis en cache

    @patch('apps.combats.services.call_model')
    def test_invented_verse_replaced_by_anchor(self, call):
        call.return_value = model_reply(book=6, chapter=99, start=1)
        cid = self.create(duration_days=7).data['id']
        Combat.objects.filter(pk=cid).update(
            started_on=timezone.localdate() - timedelta(days=6))
        r = self.client.get(f'{BASE}{cid}/days/7/')  # dernier jour → Josué 6:20
        self.assertEqual(r.data['content']['verse']['reference'], 'Josué 6:20')

    @patch('apps.combats.services.call_model', side_effect=RuntimeError('quota'))
    def test_fallback_then_regenerated(self, call):
        cid = self.create().data['id']
        Combat.objects.filter(pk=cid).update(
            started_on=timezone.localdate() - timedelta(days=6))
        r = self.client.get(f'{BASE}{cid}/days/7/')
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.data['is_fallback'])
        self.assertIn('Briser l\'autel familial', r.data['content']['prayer']['warfare'])
        self.client.post(f'{BASE}{cid}/days/7/steps/', {'step': 'verse'}, format='json')

        call.side_effect, call.return_value = None, model_reply()
        r = self.client.get(f'{BASE}{cid}/days/7/')
        self.assertFalse(r.data['is_fallback'])
        self.assertTrue(r.data['steps']['verse'])  # étape conservée

    @patch('apps.combats.services.call_model')
    def test_incomplete_reply_uses_fallback(self, call):
        reply = model_reply()
        reply['prayer'].pop('warfare')
        call.return_value = reply
        cid = self.create().data['id']
        self.assertTrue(self.client.get(f'{BASE}{cid}/days/1/').data['is_fallback'])

    def test_future_day_refused(self):
        cid = self.create().data['id']
        self.assertEqual(self.client.get(f'{BASE}{cid}/days/2/').status_code, 400)
        self.assertEqual(self.client.get(f'{BASE}{cid}/days/8/').status_code, 404)

    # --- Étapes, victoire, journal -----------------------------------------

    @patch('apps.combats.services.call_model', return_value=model_reply())
    def test_steps_complete_day(self, _):
        cid = self.create().data['id']
        url = f'{BASE}{cid}/days/1/'
        self.assertEqual(self.client.post(url + 'steps/', {'step': 'verse'},
                                          format='json').status_code, 400)  # pas ouvert
        self.client.get(url)
        for step in ('verse', 'meditation', 'prayer'):
            r = self.client.post(url + 'steps/', {'step': step}, format='json')
            self.assertFalse(r.data['completed'])
        r = self.client.post(url + 'steps/', {'step': 'action'}, format='json')
        self.assertTrue(r.data['completed'])
        combat = self.client.get(f'{BASE}{cid}/').data
        self.assertEqual(combat['days_completed'], 1)
        self.assertEqual(combat['streak'], 1)
        r = self.client.post(url + 'steps/', {'step': 'action', 'done': False},
                             format='json')
        self.assertFalse(r.data['completed'])

    def test_victory_and_abandon(self):
        cid = self.create().data['id']
        r = self.client.post(f'{BASE}{cid}/victory/', {'testimony': 'Gloire à Dieu'},
                             format='json')
        self.assertEqual(r.data['status'], 'victory')
        self.assertEqual(r.data['testimony'], 'Gloire à Dieu')
        cid2 = self.create().data['id']
        self.assertEqual(self.client.post(f'{BASE}{cid2}/abandon/').data['status'],
                         'abandoned')
        self.assertEqual(len(self.client.get(BASE + '?status=active').data), 0)

    def test_journal(self):
        cid = self.create().data['id']
        r = self.client.post(f'{BASE}{cid}/journal/',
                             {'kind': 'sign', 'text': 'Un appel inattendu', 'day_number': 1},
                             format='json')
        self.assertEqual(r.status_code, 201, r.content)
        self.assertEqual(len(self.client.get(f'{BASE}{cid}/journal/').data), 1)
        self.assertEqual(
            self.client.delete(f"{BASE}{cid}/journal/{r.data['id']}/").status_code, 204)
        self.assertEqual(len(self.client.get(f'{BASE}{cid}/journal/').data), 0)


class StreakTests(APITestCase):
    def test_streak(self):
        self.assertEqual(streak({1, 2, 3}, 3), 3)
        self.assertEqual(streak({1, 2, 3}, 4), 3)   # aujourd'hui pas encore fait
        self.assertEqual(streak({1, 2, 3}, 5), 0)   # hier manqué
        self.assertEqual(streak({1, 3, 4}, 4), 2)
        self.assertEqual(streak(set(), 1), 0)
