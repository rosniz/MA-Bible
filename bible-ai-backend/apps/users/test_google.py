from unittest import mock

from django.test import override_settings
from django.urls import reverse
from rest_framework.test import APITestCase

from .models import User

URL = reverse('users:google-login')


def _info(**extra):
    return {'iss': 'https://accounts.google.com', 'email': 'Marie@Example.com', 'email_verified': True,
            'given_name': 'Marie', **extra}


@override_settings(GOOGLE_OAUTH_CLIENT_IDS=['web-client.apps.googleusercontent.com'])
class GoogleLoginTests(APITestCase):
    def post(self, info=None, error=None):
        patch = mock.patch('apps.users.google.id_token.verify_oauth2_token',
                           side_effect=error, return_value=info)
        with patch as verify:
            res = self.client.post(URL, {'id_token': 'jeton'}, format='json')
        return res, verify

    def test_cree_un_compte_sans_mot_de_passe(self):
        res, verify = self.post(_info())
        self.assertEqual(res.status_code, 200)
        self.assertTrue(res.data['created'])
        self.assertIn('access', res.data)
        user = User.objects.get(email='marie@example.com')
        self.assertEqual(user.first_name, 'Marie')
        self.assertFalse(user.has_usable_password())
        self.assertFalse(res.data['user']['has_password'])
        self.assertEqual(verify.call_args.kwargs['audience'], ['web-client.apps.googleusercontent.com'])

    def test_retrouve_le_compte_existant_par_son_email(self):
        user = User.objects.create_user(email='marie@example.com', password='Secret-123!', first_name='M')
        res, _ = self.post(_info())
        self.assertEqual(res.status_code, 200)
        self.assertFalse(res.data['created'])
        self.assertEqual(res.data['user']['id'], user.id)
        self.assertEqual(User.objects.count(), 1)

    def test_refuse_un_jeton_invalide(self):
        res, _ = self.post(error=ValueError('signature'))
        self.assertEqual(res.status_code, 401)
        self.assertEqual(User.objects.count(), 0)

    def test_refuse_un_email_non_verifie(self):
        res, _ = self.post(_info(email_verified=False))
        self.assertEqual(res.status_code, 400)

    def test_refuse_un_autre_emetteur(self):
        res, _ = self.post(_info(iss='evil.example.com'))
        self.assertEqual(res.status_code, 401)

    @override_settings(GOOGLE_OAUTH_CLIENT_IDS=[])
    def test_non_configure(self):
        res, _ = self.post(_info())
        self.assertEqual(res.status_code, 503)


class PasswordlessAccountTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(email='g@example.com', password=None, first_name='G')
        self.client.force_authenticate(self.user)

    def test_choisit_un_mot_de_passe_sans_ancien(self):
        res = self.client.post(reverse('users:change-password'), {'new_password': 'Nouveau-Mot-2026!'}, format='json')
        self.assertEqual(res.status_code, 200)
        self.user.refresh_from_db()
        self.assertTrue(self.user.check_password('Nouveau-Mot-2026!'))

    def test_supprime_le_compte_en_retapant_son_email(self):
        url = reverse('users:delete-account')
        self.assertEqual(self.client.post(url, {'email': 'autre@example.com'}, format='json').status_code, 400)
        self.assertEqual(self.client.post(url, {'email': 'G@example.com'}, format='json').status_code, 204)
        self.assertFalse(User.objects.filter(pk=self.user.pk).exists())

    def test_un_compte_avec_mot_de_passe_doit_donner_l_ancien(self):
        self.user.set_password('Ancien-Mot-2026!')
        self.user.save()
        res = self.client.post(reverse('users:change-password'), {'new_password': 'Nouveau-Mot-2026!'}, format='json')
        self.assertEqual(res.status_code, 400)
