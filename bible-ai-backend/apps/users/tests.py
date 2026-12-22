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
