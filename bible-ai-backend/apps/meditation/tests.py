from unittest.mock import patch

from rest_framework.test import APITestCase

from apps.bible.models import Book, Chapter, Verse
from apps.combats.models import Combat
from apps.users.models import User

from .models import GuestUsage, MeditationSession
from .views import DAILY_MESSAGE_LIMIT

BASE = '/api/v1/meditations/'


def guide(text='Demeure en lui.', title='Demeurer en Christ', book=43, chapter=15, start=5):
    return {'title': title, 'reply': text,
            'verses': [{'book': book, 'chapter': chapter, 'verse_start': start, 'verse_end': start},
                       {'book': 43, 'chapter': 99, 'verse_start': 1}],  # inventé → ignoré
            'suggestions': ['Comment demeurer ?', 'Prie avec moi']}


class MeditationApiTests(APITestCase):
    @classmethod
    def setUpTestData(cls):
        jean = Book.objects.create(name='Jean', testament='NT', order=43, abbreviation='jn',
                                   chapter_count=21)
        ch = Chapter.objects.create(book=jean, number=15, verse_count=27)
        for n in range(1, 8):
            Verse.objects.create(chapter=ch, number=n, text=f'Jean 15 v{n}.')
        cls.user = User.objects.create_user(email='m@example.com', password='x', first_name='M')
        cls.other = User.objects.create_user(email='o@example.com', password='x', first_name='O')

    def setUp(self):
        self.client.force_authenticate(self.user)

    def test_requires_auth(self):
        self.client.force_authenticate(None)
        self.assertEqual(self.client.get(BASE).status_code, 401)

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_start_on_passage(self, call):
        r = self.client.post(BASE, {'text': 'Que veut dire demeurer ?',
                                    'passage': {'book': 43, 'chapter': 15, 'verse_start': 4,
                                                'verse_end': 5}}, format='json')
        self.assertEqual(r.status_code, 201, r.content)
        self.assertEqual(r.data['source'], 'verse')
        self.assertEqual(r.data['title'], 'Demeurer en Christ')
        self.assertEqual(r.data['passage']['reference'], 'Jean 15:4-5')
        msgs = r.data['messages']
        self.assertEqual([m['role'] for m in msgs], ['user', 'assistant'])
        self.assertEqual(len(msgs[1]['verses']), 1)  # le verset inventé est écarté
        self.assertEqual(msgs[1]['verses'][0]['text'], 'Jean 15 v5.')
        self.assertIn('Jean 15:4-5', call.call_args[0][0])  # le passage est dans le prompt

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_continue_conversation_with_history(self, call):
        sid = self.client.post(BASE, {'text': 'Je suis fatigué'}, format='json').data['id']
        r = self.client.post(f'{BASE}{sid}/messages/', {'text': 'Merci, et ensuite ?'}, format='json')
        self.assertEqual(r.status_code, 201, r.content)
        self.assertEqual([m['role'] for m in r.data], ['user', 'assistant'])
        self.assertIn('Je suis fatigué', call.call_args[0][0])  # historique transmis
        detail = self.client.get(f'{BASE}{sid}/').data
        self.assertEqual(len(detail['messages']), 4)
        self.assertEqual(self.client.get(BASE).data['results'][0]['preview'], 'Demeure en lui.')

    @patch('apps.meditation.services.call_model', side_effect=RuntimeError('quota'))
    def test_guide_unavailable_saves_nothing(self, _):
        r = self.client.post(BASE, {'text': 'Bonjour'}, format='json')
        self.assertEqual(r.status_code, 503)
        self.assertEqual(MeditationSession.objects.count(), 0)

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_failed_follow_up_keeps_history_clean(self, call):
        sid = self.client.post(BASE, {'text': 'Bonjour'}, format='json').data['id']
        call.side_effect = RuntimeError('quota')
        r = self.client.post(f'{BASE}{sid}/messages/', {'text': 'Encore'}, format='json')
        self.assertEqual(r.status_code, 503)
        self.assertEqual(len(self.client.get(f'{BASE}{sid}/').data['messages']), 2)

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_combat_context_and_ownership(self, call):
        mine = Combat.objects.create(user=self.user, category='healing', title='Guérir mon dos',
                                     duration_days=7)
        theirs = Combat.objects.create(user=self.other, category='healing', title='X',
                                       duration_days=7)
        r = self.client.post(BASE, {'text': 'Aide-moi', 'combat': mine.pk}, format='json')
        self.assertEqual(r.data['source'], 'combat')
        self.assertIn('Guérir mon dos', call.call_args[0][0])
        r = self.client.post(BASE, {'text': 'Aide-moi', 'combat': theirs.pk}, format='json')
        self.assertEqual(r.status_code, 400)

    def test_unknown_passage(self):
        r = self.client.post(BASE, {'text': 'x', 'passage': {'book': 43, 'chapter': 99,
                                                             'verse_start': 1}}, format='json')
        self.assertEqual(r.status_code, 400)

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_other_user_and_delete(self, _):
        sid = self.client.post(BASE, {'text': 'Bonjour'}, format='json').data['id']
        self.client.force_authenticate(self.other)
        self.assertEqual(self.client.get(f'{BASE}{sid}/').status_code, 404)
        self.client.force_authenticate(self.user)
        self.assertEqual(self.client.delete(f'{BASE}{sid}/').status_code, 204)

    @patch('apps.meditation.services.call_model', return_value=guide())
    @patch('apps.meditation.views.DAILY_MESSAGE_LIMIT', 2)
    def test_daily_quota(self, _):
        sid = self.client.post(BASE, {'text': '1'}, format='json').data['id']
        self.assertEqual(self.client.post(f'{BASE}{sid}/messages/', {'text': '2'},
                                          format='json').status_code, 201)
        self.assertEqual(self.client.post(f'{BASE}{sid}/messages/', {'text': '3'},
                                          format='json').status_code, 429)
        self.assertGreater(DAILY_MESSAGE_LIMIT, 2)


class GuestMeditationTests(APITestCase):
    URL = '/api/v1/meditations/guest/'

    @classmethod
    def setUpTestData(cls):
        jean = Book.objects.create(name='Jean', testament='NT', order=43, abbreviation='jn',
                                   chapter_count=21)
        ch = Chapter.objects.create(book=jean, number=15, verse_count=27)
        Verse.objects.create(chapter=ch, number=5, text='Je suis le cep, vous êtes les sarments.')

    def post(self, device='0123456789abcdef', **kw):
        return self.client.post(self.URL, {'device': device, 'text': 'Je suis fatigué', **kw}, format='json')

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_three_free_messages_then_account(self, _):
        for remaining in (2, 1, 0):
            r = self.post(history=[{'role': 'user', 'text': 'Bonjour'}, {'role': 'assistant', 'text': 'Paix'}])
            self.assertEqual(r.status_code, 200, r.content)
            self.assertEqual(r.data['remaining'], remaining)
            self.assertEqual(r.data['verses'][0]['reference'], 'Jean 15:5')
        r = self.post()
        self.assertEqual(r.status_code, 429)
        self.assertEqual(r.data['code'], 'guest_limit')
        self.assertFalse(MeditationSession.objects.exists())  # rien n'est enregistré

    @patch('apps.meditation.services.call_model', side_effect=RuntimeError('quota'))
    def test_failure_does_not_consume_quota(self, _):
        self.assertEqual(self.post().status_code, 503)
        self.assertEqual(GuestUsage.objects.filter(count__gt=0).count(), 0)

    @patch('apps.meditation.services.call_model', return_value=guide())
    def test_ip_limit_across_devices(self, _):
        for i in range(10):
            self.assertEqual(self.post(device=f'device-{i:012d}').status_code, 200)
        self.assertEqual(self.post(device='another-device-0000').status_code, 429)

    def test_rejects_bad_device(self):
        self.assertEqual(self.post(device='x').status_code, 400)
