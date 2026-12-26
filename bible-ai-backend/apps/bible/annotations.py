"""
Synchronisation des surlignages, notes et favoris entre les appareils d'un compte.

L'app envoie ses changements depuis la dernière synchronisation et reçoit ceux
arrivés d'ailleurs. Pour une même annotation, le changement le plus récent
(heure de l'appareil) l'emporte.
"""
from django.db import transaction
from django.utils import timezone
from django.utils.dateparse import parse_datetime
from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import Annotation

MAX_CHANGES = 5000


class ChangeSerializer(serializers.Serializer):
    kind = serializers.ChoiceField(choices=[k for k, _ in Annotation.KIND_CHOICES])
    book_id = serializers.IntegerField(min_value=1, max_value=66)
    chapter = serializers.IntegerField(min_value=1, max_value=200)
    verse = serializers.IntegerField(min_value=1, max_value=200)
    value = serializers.CharField(allow_blank=True, max_length=4000, default='')
    deleted = serializers.BooleanField(default=False)
    changed_at = serializers.IntegerField(min_value=0)


class SyncSerializer(serializers.Serializer):
    since = serializers.CharField(required=False, allow_null=True, allow_blank=True)
    changes = ChangeSerializer(many=True, default=list)

    def validate_changes(self, value):
        if len(value) > MAX_CHANGES:
            raise serializers.ValidationError(f'{MAX_CHANGES} changements au plus par envoi.')
        return value

    def validate_since(self, value):
        if not value:
            return None
        parsed = parse_datetime(value)
        if parsed is None:
            raise serializers.ValidationError('Date invalide.')
        return parsed


def _out(a):
    return {
        'kind': a.kind, 'book_id': a.book_id, 'chapter': a.chapter, 'verse': a.verse,
        'value': a.value, 'deleted': a.deleted, 'changed_at': a.changed_at,
    }


class AnnotationSyncView(APIView):
    permission_classes = [IsAuthenticated]

    @extend_schema(tags=['Bible'], summary='Synchroniser surlignages, notes, favoris et chapitres lus', request=SyncSerializer)
    def post(self, request):
        s = SyncSerializer(data=request.data)
        s.is_valid(raise_exception=True)
        user = request.user
        # Le curseur est pris avant d'écrire : rien d'arrivé pendant la requête n'est manqué.
        cursor = timezone.now()
        with transaction.atomic():
            for c in s.validated_data['changes']:
                key = {'kind': c['kind'], 'book_id': c['book_id'], 'chapter': c['chapter'], 'verse': c['verse']}
                current = Annotation.objects.select_for_update().filter(user=user, **key).first()
                if current is not None and current.changed_at >= c['changed_at']:
                    continue
                value = '' if c['deleted'] or c['kind'] in ('favorite', 'read') else c['value']
                Annotation.objects.update_or_create(
                    user=user, **key,
                    defaults={'value': value, 'deleted': c['deleted'], 'changed_at': c['changed_at']},
                )
        since = s.validated_data.get('since')
        items = Annotation.objects.filter(user=user)
        if since is None:
            items = items.filter(deleted=False)  # premier passage : l'état actuel suffit
        else:
            items = items.filter(updated_at__gt=since)
        return Response({'cursor': cursor.isoformat(), 'items': [_out(a) for a in items]})
