import hashlib
from datetime import timedelta
from types import SimpleNamespace

from django.db import transaction
from django.db.models import F
from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import mixins, serializers, status, viewsets
from rest_framework.decorators import action, api_view, permission_classes
from rest_framework.exceptions import Throttled, ValidationError
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response

from apps.combats.models import Combat
from apps.combats.services import resolve_verse

from .models import GuestUsage, MeditationMessage, MeditationSession
from .services import HISTORY_MESSAGES, GuideUnavailable, generate, reply

DAILY_MESSAGE_LIMIT = 80
GUEST_DAILY_LIMIT = 3      # par téléphone
GUEST_IP_DAILY_LIMIT = 10  # par adresse IP (plusieurs téléphones, réinstallations)


class MessageSerializer(serializers.ModelSerializer):
    class Meta:
        model = MeditationMessage
        fields = ['id', 'role', 'text', 'verses', 'suggestions', 'created_at']


class SessionListSerializer(serializers.ModelSerializer):
    preview = serializers.SerializerMethodField()

    class Meta:
        model = MeditationSession
        fields = ['id', 'title', 'source', 'passage', 'combat', 'preview', 'updated_at']

    def get_preview(self, obj) -> str:
        last = obj.messages.filter(role='assistant').order_by('-created_at', '-id').first()
        return last.text[:140] if last else ''


class SessionSerializer(SessionListSerializer):
    messages = MessageSerializer(many=True, read_only=True)

    class Meta(SessionListSerializer.Meta):
        fields = SessionListSerializer.Meta.fields + ['messages']


class PassageInput(serializers.Serializer):
    book = serializers.IntegerField(min_value=1, max_value=66)
    chapter = serializers.IntegerField(min_value=1)
    verse_start = serializers.IntegerField(min_value=1)
    verse_end = serializers.IntegerField(min_value=1, required=False)


class StartSerializer(serializers.Serializer):
    text = serializers.CharField(max_length=2000)
    passage = PassageInput(required=False)
    combat = serializers.IntegerField(required=False)
    profile = serializers.ChoiceField(choices=[c for c, _ in Combat.PROFILE_CHOICES], default='adult')
    language = serializers.ChoiceField(choices=['fr', 'en'], default='fr')


class TextSerializer(serializers.Serializer):
    text = serializers.CharField(max_length=2000)


@extend_schema(tags=['Méditation'])
class MeditationViewSet(mixins.ListModelMixin, mixins.RetrieveModelMixin,
                        mixins.DestroyModelMixin, viewsets.GenericViewSet):
    permission_classes = [IsAuthenticated]
    lookup_value_regex = r'\d+'

    def get_queryset(self):
        return MeditationSession.objects.filter(user=self.request.user).select_related('combat')

    def get_serializer_class(self):
        return SessionListSerializer if self.action == 'list' else SessionSerializer

    def _check_quota(self):
        since = timezone.now() - timedelta(days=1)
        sent = MeditationMessage.objects.filter(session__user=self.request.user, role='user',
                                                created_at__gte=since).count()
        if sent >= DAILY_MESSAGE_LIMIT:
            raise Throttled(detail='Tu as beaucoup médité aujourd\'hui. Reviens demain pour continuer.')

    def _answer(self, session, text):
        try:
            with transaction.atomic():
                return reply(session, text)
        except GuideUnavailable:
            return None

    @extend_schema(summary='Commencer une méditation', request=StartSerializer,
                   responses=SessionSerializer)
    def create(self, request):
        self._check_quota()
        data = StartSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        d = data.validated_data

        passage, combat, source = None, None, 'free'
        if 'passage' in d:
            p = d['passage']
            passage = resolve_verse(p['book'], p['chapter'], p['verse_start'], p.get('verse_end'),
                                    d['language'])
            if passage is None:
                raise ValidationError({'passage': 'Ce passage est introuvable.'})
            source = 'verse'
        if 'combat' in d:
            combat = Combat.objects.filter(pk=d['combat'], user=request.user).first()
            if combat is None:
                raise ValidationError({'combat': 'Combat introuvable.'})
            source = 'combat' if passage is None else source

        session = MeditationSession(user=request.user, source=source, passage=passage,
                                    combat=combat, profile=d['profile'], language=d['language'])
        with transaction.atomic():
            session.save()
            answer = self._answer(session, d['text'])
            if answer is None:
                transaction.set_rollback(True)
        if answer is None:
            return Response({'detail': 'Le guide ne répond pas pour le moment. Réessaie dans un instant.'},
                            status=status.HTTP_503_SERVICE_UNAVAILABLE)
        return Response(SessionSerializer(session).data, status=status.HTTP_201_CREATED)

    @extend_schema(summary='Continuer la méditation', request=TextSerializer,
                   responses=MessageSerializer(many=True))
    @action(detail=True, methods=['post'])
    def messages(self, request, pk=None):
        self._check_quota()
        session = self.get_object()
        data = TextSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        answer = self._answer(session, data.validated_data['text'])
        if answer is None:
            return Response({'detail': 'Le guide ne répond pas pour le moment. Réessaie dans un instant.'},
                            status=status.HTTP_503_SERVICE_UNAVAILABLE)
        # Renvoie le message de la personne et la réponse.
        last_two = session.messages.order_by('-created_at', '-id')[:2]
        return Response(MessageSerializer(reversed(list(last_two)), many=True).data,
                        status=status.HTTP_201_CREATED)


# --- Méditation sans compte --------------------------------------------------

class GuestTurn(serializers.Serializer):
    role = serializers.ChoiceField(choices=['user', 'assistant'])
    text = serializers.CharField(max_length=6000)


class GuestSerializer(serializers.Serializer):
    device = serializers.RegexField(r'^[A-Za-z0-9-]{16,64}$')
    text = serializers.CharField(max_length=1000)
    passage = PassageInput(required=False)
    history = serializers.ListField(child=GuestTurn(), max_length=HISTORY_MESSAGES, required=False,
                                    default=list)
    profile = serializers.ChoiceField(choices=[c for c, _ in Combat.PROFILE_CHOICES], default='adult')
    language = serializers.ChoiceField(choices=['fr', 'en'], default='fr')


def client_ip(request) -> str:
    # Nginx ajoute l'adresse du client en dernier dans X-Forwarded-For.
    forwarded = request.META.get('HTTP_X_FORWARDED_FOR', '')
    return (forwarded.split(',')[-1].strip() if forwarded else request.META.get('REMOTE_ADDR', '')) or '?'


def _guest_keys(device: str, request) -> list[tuple[str, int]]:
    ip = hashlib.sha256(client_ip(request).encode()).hexdigest()[:32]
    return [(f'd:{device}', GUEST_DAILY_LIMIT), (f'ip:{ip}', GUEST_IP_DAILY_LIMIT)]


@extend_schema(tags=['Méditation'], summary='Méditer sans compte (3 messages par jour)',
               request=GuestSerializer)
@api_view(['POST'])
@permission_classes([AllowAny])
def guest(request):
    """Rien n'est enregistré : l'app renvoie l'historique récent à chaque message."""
    data = GuestSerializer(data=request.data)
    data.is_valid(raise_exception=True)
    d = data.validated_data
    today = timezone.localdate()
    keys = _guest_keys(d['device'], request)
    used = {u.key: u.count for u in GuestUsage.objects.filter(day=today, key__in=[k for k, _ in keys])}
    if any(used.get(k, 0) >= limit for k, limit in keys):
        return Response({'detail': 'Tu as utilisé tes méditations gratuites du jour. Crée un compte '
                                   'pour continuer.', 'code': 'guest_limit', 'remaining': 0},
                        status=status.HTTP_429_TOO_MANY_REQUESTS)

    passage = None
    if 'passage' in d:
        p = d['passage']
        passage = resolve_verse(p['book'], p['chapter'], p['verse_start'], p.get('verse_end'),
                                d['language'])
    session = SimpleNamespace(pk=None, language=d['language'], profile=d['profile'],
                              passage=passage, combat_id=None)
    history = [SimpleNamespace(role=t['role'], text=t['text']) for t in d['history']]
    try:
        out = generate(session, history, d['text'])
    except GuideUnavailable:
        return Response({'detail': 'Le guide ne répond pas pour le moment. Réessaie dans un instant.'},
                        status=status.HTTP_503_SERVICE_UNAVAILABLE)

    # Les compteurs ne servent que le jour même : ceux des jours passés sont effacés.
    GuestUsage.objects.filter(day__lt=today).delete()
    for key, _ in keys:
        GuestUsage.objects.get_or_create(key=key, day=today)
        GuestUsage.objects.filter(key=key, day=today).update(count=F('count') + 1)
    device_used = used.get(keys[0][0], 0) + 1
    return Response({**out, 'passage': passage,
                     'remaining': max(0, GUEST_DAILY_LIMIT - device_used)})

