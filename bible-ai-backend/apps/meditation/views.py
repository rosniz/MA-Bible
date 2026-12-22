from datetime import timedelta

from django.db import transaction
from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import mixins, serializers, status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import Throttled, ValidationError
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from apps.combats.models import Combat
from apps.combats.services import resolve_verse

from .models import MeditationMessage, MeditationSession
from .services import GuideUnavailable, reply

DAILY_MESSAGE_LIMIT = 80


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
            passage = resolve_verse(p['book'], p['chapter'], p['verse_start'], p.get('verse_end'))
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
