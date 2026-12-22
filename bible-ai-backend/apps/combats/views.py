import json

from django.db.models import Prefetch
from django.http import HttpResponse
from drf_spectacular.utils import extend_schema
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action, api_view, permission_classes
from rest_framework.exceptions import NotFound, ValidationError
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response

from .catalog import CATEGORIES
from .models import Combat, CombatDay
from .serializers import (CombatDaySerializer, CombatSerializer, JournalEntrySerializer,
                          StepSerializer, VictorySerializer)
from .services import get_or_create_day
from .voice import VoiceUnavailable, get_or_create_audio


@extend_schema(tags=['Combats'], summary='Catégories de combat')
@api_view(['GET'])
@permission_classes([AllowAny])
def categories(request):
    return Response([
        {'key': key, 'fr': c['fr'], 'en': c['en'], 'icon': c['icon'],
         'durations': [7, 21, 40]}
        for key, c in CATEGORIES.items()
    ])


@extend_schema(tags=['Combats'])
class CombatViewSet(mixins.ListModelMixin, mixins.CreateModelMixin,
                    mixins.RetrieveModelMixin, mixins.UpdateModelMixin,
                    mixins.DestroyModelMixin, viewsets.GenericViewSet):
    serializer_class = CombatSerializer
    permission_classes = [IsAuthenticated]
    pagination_class = None
    lookup_value_regex = r'\d+'

    def get_queryset(self):
        qs = Combat.objects.filter(user=self.request.user).prefetch_related(
            Prefetch('days', queryset=CombatDay.objects.only(
                'id', 'combat_id', 'day_number', 'completed_at', 'content')))
        status_filter = self.request.query_params.get('status')
        if status_filter:
            qs = qs.filter(status=status_filter)
        return qs

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

    def _day(self, combat: Combat, day_number) -> int:
        n = int(day_number)
        if not 1 <= n <= combat.duration_days:
            raise NotFound('Ce jour n\'existe pas dans ce combat.')
        if n > combat.current_day() and combat.status == Combat.STATUS_ACTIVE:
            raise ValidationError({'detail': 'Ce jour n\'est pas encore arrivé.'})
        return n

    @extend_schema(summary='Contenu d\'un jour (généré au premier accès)',
                   responses=CombatDaySerializer)
    @action(detail=True, methods=['get'], url_path=r'days/(?P<day_number>\d+)')
    def day(self, request, pk=None, day_number=None):
        combat = self.get_object()
        n = self._day(combat, day_number)
        if combat.status != Combat.STATUS_ACTIVE:
            day = combat.days.filter(day_number=n).first()
            if day is None:
                raise NotFound('Ce jour n\'a pas été prié.')
        else:
            day = get_or_create_day(combat, n)
        return Response(CombatDaySerializer(day).data)

    @extend_schema(summary='Cocher ou décocher une étape du jour', request=StepSerializer,
                   responses=CombatDaySerializer)
    @action(detail=True, methods=['post'], url_path=r'days/(?P<day_number>\d+)/steps')
    def step(self, request, pk=None, day_number=None):
        combat = self.get_object()
        n = self._day(combat, day_number)
        data = StepSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        day = combat.days.filter(day_number=n).first()
        if day is None:
            raise ValidationError({'detail': 'Ouvre d\'abord le contenu de ce jour.'})
        day.set_step(data.validated_data['step'], data.validated_data['done'])
        return Response(CombatDaySerializer(day).data)

    @extend_schema(summary='La prière du jour lue à voix haute (MP3)', responses={(200, 'audio/mpeg'): bytes})
    @action(detail=True, methods=['get'], url_path=r'days/(?P<day_number>\d+)/audio')
    def audio(self, request, pk=None, day_number=None):
        """MP3 de la prière. En-têtes : X-Prayer-Parts (JSON, début de chaque partie)
        et X-Prayer-Duration-Ms. Généré au premier appel (quelques dizaines de secondes)."""
        combat = self.get_object()
        n = self._day(combat, day_number)
        day = combat.days.filter(day_number=n).first()
        if day is None:
            raise ValidationError({'detail': 'Ouvre d\'abord le contenu de ce jour.'})
        voice = 'male' if request.query_params.get('voice') == 'male' else 'female'
        try:
            audio = get_or_create_audio(day, voice)
        except VoiceUnavailable:
            return Response({'detail': 'La voix n\'est pas disponible pour le moment. Réessaie dans un instant.'},
                            status=status.HTTP_503_SERVICE_UNAVAILABLE)
        res = HttpResponse(bytes(audio.mp3), content_type='audio/mpeg')
        res['X-Prayer-Parts'] = json.dumps(audio.parts, separators=(',', ':'))
        res['X-Prayer-Duration-Ms'] = str(audio.duration_ms)
        res['Cache-Control'] = 'private, max-age=86400'
        return res

    @extend_schema(summary='La muraille est tombée', request=VictorySerializer,
                   responses=CombatSerializer)
    @action(detail=True, methods=['post'])
    def victory(self, request, pk=None):
        combat = self.get_object()
        data = VictorySerializer(data=request.data)
        data.is_valid(raise_exception=True)
        combat.declare_victory(data.validated_data.get('testimony', ''))
        return Response(self.get_serializer(combat).data)

    @extend_schema(summary='Abandonner le combat', request=None, responses=CombatSerializer)
    @action(detail=True, methods=['post'])
    def abandon(self, request, pk=None):
        combat = self.get_object()
        combat.status = Combat.STATUS_ABANDONED
        combat.save(update_fields=['status', 'updated_at'])
        return Response(self.get_serializer(combat).data)

    @extend_schema(summary='Journal des signes', request=JournalEntrySerializer,
                   responses=JournalEntrySerializer(many=True))
    @action(detail=True, methods=['get', 'post'])
    def journal(self, request, pk=None):
        combat = self.get_object()
        if request.method == 'GET':
            return Response(JournalEntrySerializer(combat.journal.all(), many=True).data)
        data = JournalEntrySerializer(data=request.data)
        data.is_valid(raise_exception=True)
        entry = data.save(combat=combat)
        return Response(JournalEntrySerializer(entry).data, status=status.HTTP_201_CREATED)

    @extend_schema(summary='Supprimer une entrée du journal', request=None, responses=None)
    @action(detail=True, methods=['delete'], url_path=r'journal/(?P<entry_id>\d+)')
    def journal_entry(self, request, pk=None, entry_id=None):
        combat = self.get_object()
        deleted, _ = combat.journal.filter(pk=entry_id).delete()
        if not deleted:
            raise NotFound()
        return Response(status=status.HTTP_204_NO_CONTENT)
