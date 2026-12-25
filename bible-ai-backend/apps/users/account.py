"""
Mot de passe oublié (code par e-mail) et suppression du compte.
"""
import logging
import secrets

from django.conf import settings
from django.contrib.auth.hashers import check_password, make_password
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError
from django.core.mail import send_mail
from django.db import transaction
from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView

from .models import PasswordResetCode, User

logger = logging.getLogger(__name__)

_MAIL = {
    'fr': (
        'Jéricho : ton code pour changer de mot de passe',
        "Bonjour {name},\n\n"
        "Voici ton code pour choisir un nouveau mot de passe dans Jéricho :\n\n"
        "    {code}\n\n"
        "Il est valable 15 minutes. Si tu n'as rien demandé, ignore ce message : "
        "ton mot de passe ne change pas.\n\n"
        "L'équipe Jéricho",
    ),
    'en': (
        'Jéricho: your code to reset your password',
        "Hello {name},\n\n"
        "Here is your code to choose a new password in Jéricho:\n\n"
        "    {code}\n\n"
        "It is valid for 15 minutes. If you didn't ask for it, ignore this message: "
        "your password stays the same.\n\n"
        "The Jéricho team",
    ),
}


def _find_user(email):
    return User.objects.filter(email__iexact=(email or '').strip(), is_active=True).first()


class PasswordResetRequestSerializer(serializers.Serializer):
    email = serializers.EmailField()
    language = serializers.ChoiceField(choices=['fr', 'en'], default='fr')


class PasswordResetConfirmSerializer(serializers.Serializer):
    email = serializers.EmailField()
    code = serializers.RegexField(r'^\d{6}$')
    new_password = serializers.CharField(write_only=True)


class AccountDeleteSerializer(serializers.Serializer):
    password = serializers.CharField(write_only=True, required=False, allow_blank=True)
    # Compte créé avec Google (sans mot de passe) : on confirme en retapant son e-mail.
    email = serializers.CharField(write_only=True, required=False, allow_blank=True)


class PasswordResetRequestView(APIView):
    """Envoie un code par e-mail. Répond pareil que le compte existe ou non."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'password_reset'

    @extend_schema(tags=['Authentication'], summary='Mot de passe oublié : recevoir un code',
                   request=PasswordResetRequestSerializer)
    def post(self, request):
        s = PasswordResetRequestSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = _find_user(s.validated_data['email'])
        if user is not None:
            code = f'{secrets.randbelow(10 ** 6):06d}'
            with transaction.atomic():
                user.reset_codes.all().delete()
                PasswordResetCode.objects.create(user=user, code_hash=make_password(code))
            subject, body = _MAIL[s.validated_data['language']]
            try:
                send_mail(subject, body.format(name=user.first_name or user.email, code=code),
                          settings.DEFAULT_FROM_EMAIL, [user.email])
            except Exception:  # SMTP absent ou en panne : on le dit plutôt que de laisser attendre.
                logger.exception('Envoi du code de réinitialisation impossible')
                user.reset_codes.all().delete()
                return Response({'detail': "L'e-mail n'a pas pu être envoyé. Réessaie plus tard."},
                                status=status.HTTP_503_SERVICE_UNAVAILABLE)
        return Response({'message': 'Si un compte existe pour cette adresse, un code vient de lui être envoyé.'})


class PasswordResetConfirmView(APIView):
    """Vérifie le code et enregistre le nouveau mot de passe."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'password_reset_confirm'

    @extend_schema(tags=['Authentication'], summary='Mot de passe oublié : choisir le nouveau mot de passe',
                   request=PasswordResetConfirmSerializer)
    def post(self, request):
        s = PasswordResetConfirmSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        invalid = Response({'code': ['Code invalide ou expiré.']}, status=status.HTTP_400_BAD_REQUEST)
        user = _find_user(s.validated_data['email'])
        reset = user.reset_codes.first() if user else None
        if reset is None or not reset.usable:
            return invalid
        if not check_password(s.validated_data['code'], reset.code_hash):
            reset.attempts += 1
            reset.save(update_fields=['attempts'])
            return invalid
        try:
            validate_password(s.validated_data['new_password'], user=user)
        except ValidationError as e:
            return Response({'new_password': list(e.messages)}, status=status.HTTP_400_BAD_REQUEST)
        with transaction.atomic():
            user.set_password(s.validated_data['new_password'])
            user.save(update_fields=['password'])
            user.reset_codes.all().delete()
        return Response({'message': 'Mot de passe modifié.'})


class AccountDeleteView(APIView):
    """Supprime le compte et tout ce qui s'y rattache (combats, méditations, journal)."""

    permission_classes = [IsAuthenticated]

    @extend_schema(tags=['Users'], summary='Supprimer mon compte', request=AccountDeleteSerializer)
    def post(self, request):
        s = AccountDeleteSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = request.user
        if user.has_usable_password():
            if not user.check_password(s.validated_data.get('password', '')):
                return Response({'password': ['Mot de passe incorrect.']}, status=status.HTTP_400_BAD_REQUEST)
        elif s.validated_data.get('email', '').strip().lower() != user.email.lower():
            return Response({'email': ['Adresse e-mail incorrecte.']}, status=status.HTTP_400_BAD_REQUEST)
        request.user.delete()
        return Response(status=status.HTTP_204_NO_CONTENT)
