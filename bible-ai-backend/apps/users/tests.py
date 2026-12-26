from rest_framework.test import APITestCase


class AuthFlowTests(APITestCase):
    """Inscription → connexion JWT → accès au profil."""

    email = 'test@example.com'
    password = 'UnMotDePasse-Solide-42'

    def test_register_login_profile(self):
        r = self.client.post('/api/v1/users/register/', {
            'email': self.email, 'first_name': 'Test', 'password': self.password,
        }, format='json')
        self.assertEqual(r.status_code, 201, r.content)

        r = self.client.post('/api/v1/users/login/', {
            'email': self.email, 'password': self.password,
        }, format='json')
        self.assertEqual(r.status_code, 200, r.content)
        self.assertIn('access', r.data)
        self.assertEqual(r.data['user']['email'], self.email)

        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {r.data['access']}")
        r = self.client.get('/api/v1/users/profile/')
        self.assertEqual(r.status_code, 200)

    def test_profile_requires_auth(self):
        self.assertEqual(self.client.get('/api/v1/users/profile/').status_code, 401)

    def test_wrong_password_rejected(self):
        r = self.client.post('/api/v1/users/login/', {
            'email': 'nobody@example.com', 'password': 'x',
        }, format='json')
        self.assertEqual(r.status_code, 401)


class PasswordResetTests(APITestCase):
    """Mot de passe oublié : code par e-mail, puis nouveau mot de passe."""

    def setUp(self):
        from django.core.cache import cache
        cache.clear()  # les limites de fréquence vivent dans le cache
        from .models import User
        self.user = User.objects.create_user(email='reset@example.com', password='Ancien-Mot-42', first_name='Rose')

    def _code(self):
        import re
        from django.core import mail
        return re.search(r'\b(\d{6})\b', mail.outbox[-1].body).group(1)

    def test_full_flow(self):
        from django.core import mail
        r = self.client.post('/api/v1/users/password-reset/', {'email': 'RESET@example.com'}, format='json')
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(len(mail.outbox), 1)
        self.assertEqual(mail.outbox[0].to, ['reset@example.com'])
        r = self.client.post('/api/v1/users/password-reset/confirm/', {
            'email': 'reset@example.com', 'code': self._code(), 'new_password': 'Nouveau-Mot-77',
        }, format='json')
        self.assertEqual(r.status_code, 200, r.content)
        self.user.refresh_from_db()
        self.assertTrue(self.user.check_password('Nouveau-Mot-77'))
        self.assertFalse(self.user.reset_codes.exists())

    def test_unknown_email_same_answer_no_mail(self):
        from django.core import mail
        r = self.client.post('/api/v1/users/password-reset/', {'email': 'nobody@example.com'}, format='json')
        self.assertEqual(r.status_code, 200)
        self.assertEqual(len(mail.outbox), 0)

    def test_english_mail(self):
        from django.core import mail
        self.client.post('/api/v1/users/password-reset/', {'email': 'reset@example.com', 'language': 'en'},
                         format='json')
        self.assertIn('password', mail.outbox[0].subject)

    def test_wrong_code_counts_attempts_then_locks(self):
        self.client.post('/api/v1/users/password-reset/', {'email': 'reset@example.com'}, format='json')
        good = self._code()
        wrong = '000000' if good != '000000' else '111111'
        for _ in range(5):
            r = self.client.post('/api/v1/users/password-reset/confirm/', {
                'email': 'reset@example.com', 'code': wrong, 'new_password': 'Nouveau-Mot-77',
            }, format='json')
            self.assertEqual(r.status_code, 400)
        r = self.client.post('/api/v1/users/password-reset/confirm/', {
            'email': 'reset@example.com', 'code': good, 'new_password': 'Nouveau-Mot-77',
        }, format='json')
        self.assertEqual(r.status_code, 400)  # 5 essais ratés : le bon code ne marche plus
        self.user.refresh_from_db()
        self.assertTrue(self.user.check_password('Ancien-Mot-42'))

    def test_expired_code(self):
        from datetime import timedelta
        from django.utils import timezone
        self.client.post('/api/v1/users/password-reset/', {'email': 'reset@example.com'}, format='json')
        code = self._code()
        self.user.reset_codes.update(created_at=timezone.now() - timedelta(minutes=16))
        r = self.client.post('/api/v1/users/password-reset/confirm/', {
            'email': 'reset@example.com', 'code': code, 'new_password': 'Nouveau-Mot-77',
        }, format='json')
        self.assertEqual(r.status_code, 400)

    def test_weak_password_rejected(self):
        self.client.post('/api/v1/users/password-reset/', {'email': 'reset@example.com'}, format='json')
        r = self.client.post('/api/v1/users/password-reset/confirm/', {
            'email': 'reset@example.com', 'code': self._code(), 'new_password': '12345678',
        }, format='json')
        self.assertEqual(r.status_code, 400)
        self.assertIn('new_password', r.data)
        self.assertTrue(self.user.reset_codes.exists())  # le code reste utilisable

    def test_new_request_replaces_old_code(self):
        self.client.post('/api/v1/users/password-reset/', {'email': 'reset@example.com'}, format='json')
        self.client.post('/api/v1/users/password-reset/', {'email': 'reset@example.com'}, format='json')
        self.assertEqual(self.user.reset_codes.count(), 1)


class AccountDeleteTests(APITestCase):
    """Suppression du compte, dans l'app et sur la page web."""

    def setUp(self):
        from django.core.cache import cache
        cache.clear()
        from .models import User
        self.User = User
        self.user = User.objects.create_user(email='bye@example.com', password='Au-Revoir-42', first_name='Paul')

    def test_delete_with_password(self):
        self.client.force_authenticate(self.user)
        r = self.client.post('/api/v1/users/delete-account/', {'password': 'mauvais'}, format='json')
        self.assertEqual(r.status_code, 400)
        self.assertTrue(self.User.objects.filter(pk=self.user.pk).exists())
        r = self.client.post('/api/v1/users/delete-account/', {'password': 'Au-Revoir-42'}, format='json')
        self.assertEqual(r.status_code, 204)
        self.assertFalse(self.User.objects.filter(pk=self.user.pk).exists())

    def test_delete_requires_auth(self):
        r = self.client.post('/api/v1/users/delete-account/', {'password': 'Au-Revoir-42'}, format='json')
        self.assertEqual(r.status_code, 401)

    def test_web_page(self):
        r = self.client.get('/compte/supprimer/')
        self.assertEqual(r.status_code, 200)
        self.assertContains(r, 'Supprimer mon compte')
        r = self.client.post('/compte/supprimer/', {'email': 'bye@example.com', 'password': 'faux', 'confirm': 'on'})
        self.assertContains(r, 'incorrect')
        self.assertTrue(self.User.objects.filter(pk=self.user.pk).exists())
        r = self.client.post('/compte/supprimer/', {'email': 'bye@example.com', 'password': 'Au-Revoir-42'})
        self.assertTrue(self.User.objects.filter(pk=self.user.pk).exists())  # case non cochée
        r = self.client.post('/compte/supprimer/', {
            'email': 'bye@example.com', 'password': 'Au-Revoir-42', 'confirm': 'on',
        })
        self.assertContains(r, 'Compte supprimé')
        self.assertFalse(self.User.objects.filter(pk=self.user.pk).exists())


class WebPagesTests(APITestCase):
    """Pages publiques : confidentialité, suppression d'un compte Google par lien e-mail."""

    def setUp(self):
        from django.core.cache import cache
        cache.clear()
        from .models import User
        self.User = User
        self.user = User.objects.create_user(email='google@example.com', password=None, first_name='Anne')

    def test_privacy(self):
        for url in ('/confidentialite/', '/privacy/'):
            r = self.client.get(url)
            self.assertContains(r, 'Politique de confidentialité')
            self.assertContains(r, 'Gemini')

    def test_delete_by_email_link(self):
        import re
        from django.core import mail
        r = self.client.post('/compte/supprimer/', {'email': 'google@example.com', 'password': '', 'confirm': 'on'})
        self.assertContains(r, 'Vérifie tes e-mails')
        self.assertEqual(len(mail.outbox), 1)
        link = re.search(r'https?://\S+', mail.outbox[0].body).group(0)
        path = link.split('testserver', 1)[1]
        r = self.client.get(path)
        self.assertContains(r, 'Dernière étape')
        self.assertTrue(self.User.objects.filter(pk=self.user.pk).exists())
        r = self.client.post(path)
        self.assertContains(r, 'Compte supprimé')
        self.assertFalse(self.User.objects.filter(pk=self.user.pk).exists())
        r = self.client.get(path)  # lien déjà utilisé
        self.assertEqual(r.status_code, 400)

    def test_unknown_email_same_answer(self):
        from django.core import mail
        r = self.client.post('/compte/supprimer/', {'email': 'personne@example.com', 'password': '', 'confirm': 'on'})
        self.assertContains(r, 'Vérifie tes e-mails')
        self.assertEqual(len(mail.outbox), 0)

    def test_bad_token(self):
        r = self.client.get('/compte/supprimer/confirmer/faux/')
        self.assertEqual(r.status_code, 400)
