"""Connexion avec un compte Google.

L'app obtient de Google un jeton d'identité (ID token) signé, émis pour notre identifiant
client Web. Le serveur vérifie sa signature, son émetteur et son destinataire, puis ouvre une
session Jéricho : compte retrouvé par son e-mail (vérifié par Google), ou créé sans mot de passe.
"""
import logging

from django.conf import settings
from drf_spectacular.utils import extend_schema
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token
from rest_framework import serializers, status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from .models import User
from .serializers import UserSerializer

logger = logging.getLogger(__name__)

GOOGLE_ISSUERS = ('accounts.google.com', 'https://accounts.google.com')


class GoogleLoginSerializer(serializers.Serializer):
    id_token = serializers.CharField(write_only=True, max_length=4096)


def verify_google_token(token: str) -> dict:
    """Renvoie les informations du jeton, ou lève ValueError s'il n'est pas valable."""
    info = id_token.verify_oauth2_token(token, google_requests.Request(), audience=settings.GOOGLE_OAUTH_CLIENT_IDS)
    if info.get('iss') not in GOOGLE_ISSUERS:
        raise ValueError('émetteur inattendu')
    return info


class GoogleLoginView(APIView):
    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'google_login'

    @extend_schema(tags=['Authentication'], summary='Se connecter avec Google', request=GoogleLoginSerializer)
    def post(self, request):
        s = GoogleLoginSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        if not settings.GOOGLE_OAUTH_CLIENT_IDS:
            return Response({'detail': 'Connexion Google non configurée.'}, status=status.HTTP_503_SERVICE_UNAVAILABLE)
        try:
            info = verify_google_token(s.validated_data['id_token'])
        except ValueError as e:
            logger.info('Jeton Google refusé : %s', e)
            return Response({'detail': 'Jeton Google invalide.'}, status=status.HTTP_401_UNAUTHORIZED)

        email = (info.get('email') or '').strip().lower()
        if not email or not info.get('email_verified'):
            return Response({'detail': 'Adresse e-mail Google non vérifiée.'}, status=status.HTTP_400_BAD_REQUEST)

        user = User.objects.filter(email__iexact=email).first()
        created = user is None
        if created:
            first_name = (info.get('given_name') or info.get('name') or email.split('@')[0]).strip()[:150]
            user = User.objects.create_user(email=email, password=None, first_name=first_name)
        elif not user.is_active:
            return Response({'detail': 'Ce compte est désactivé.'}, status=status.HTTP_403_FORBIDDEN)

        refresh = RefreshToken.for_user(user)
        return Response(
            {
                'refresh': str(refresh),
                'access': str(refresh.access_token),
                'user': UserSerializer(user).data,
                'created': created,
            }
        )
