import datetime
import json

from django.http import HttpResponse
from django.utils import timezone
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import serializers, status
from rest_framework.decorators import api_view, permission_classes, throttle_classes
from rest_framework.exceptions import ValidationError
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import UserRateThrottle

from apps.combats.voice import VoiceUnavailable

from .services import get_or_create, get_or_create_audio


class DevotionThrottle(UserRateThrottle):
    """Par compte, ou par adresse IP sans compte."""
    scope = 'devotion'


class QuerySerializer(serializers.Serializer):
    slot = serializers.ChoiceField(choices=['morning', 'evening'])
    date = serializers.DateField(required=False)
    lang = serializers.ChoiceField(choices=['fr', 'en'], default='fr')
    length = serializers.ChoiceField(choices=['short', 'full'], default='full')


def _params(request):
    data = QuerySerializer(data=request.query_params)
    data.is_valid(raise_exception=True)
    v = data.validated_data
    today = timezone.localdate()
    date = v.get('date') or today
    # Jour du téléphone (fuseaux horaires) : la veille, le jour même ou le lendemain.
    if abs((date - today).days) > 1:
        raise ValidationError({'date': 'Seuls hier, aujourd\'hui et demain sont disponibles.'})
    return date, v['slot'], v['lang'], v['length']


PARAMS = [
    OpenApiParameter('slot', str, enum=['morning', 'evening']),
    OpenApiParameter('date', datetime.date, required=False),
    OpenApiParameter('lang', str, enum=['fr', 'en'], required=False),
    OpenApiParameter('length', str, enum=['short', 'full'], required=False),
]


@extend_schema(summary='Le rendez-vous du matin ou du soir', parameters=PARAMS)
@api_view(['GET'])
@permission_classes([AllowAny])
@throttle_classes([DevotionThrottle])
def devotion(request):
    date, slot, lang, length = _params(request)
    d = get_or_create(date, slot, lang, length)
    return Response({'date': d.date.isoformat(), 'slot': d.slot, 'language': d.language, 'length': d.length,
                     'is_fallback': d.is_fallback, **d.content})


@extend_schema(summary='Le rendez-vous lu à voix haute (MP3)',
               parameters=[*PARAMS, OpenApiParameter('voice', str, enum=['female', 'male'], required=False)],
               responses={(200, 'audio/mpeg'): bytes})
@api_view(['GET'])
@permission_classes([AllowAny])
@throttle_classes([DevotionThrottle])
def audio(request):
    """MP3. En-têtes : X-Prayer-Parts (JSON, début de chaque partie) et X-Prayer-Duration-Ms."""
    date, slot, lang, length = _params(request)
    d = get_or_create(date, slot, lang, length)
    if d.is_fallback:
        return Response({'detail': 'Le rendez-vous se prépare. Réessaie dans un instant.'},
                        status=status.HTTP_503_SERVICE_UNAVAILABLE)
    voice = 'male' if request.query_params.get('voice') == 'male' else 'female'
    try:
        a = get_or_create_audio(d, voice)
    except VoiceUnavailable:
        return Response({'detail': 'La voix n\'est pas disponible pour le moment. Réessaie dans un instant.'},
                        status=status.HTTP_503_SERVICE_UNAVAILABLE)
    res = HttpResponse(bytes(a.mp3), content_type='audio/mpeg')
    res['X-Prayer-Parts'] = json.dumps(a.parts, separators=(',', ':'))
    res['X-Prayer-Duration-Ms'] = str(a.duration_ms)
    res['Cache-Control'] = 'public, max-age=86400'
    return res
