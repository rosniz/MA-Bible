from django.utils import timezone
from rest_framework import serializers

from .models import STEPS, Combat, CombatDay, JournalEntry

MAX_ACTIVE_COMBATS = 3


def streak(completed_days: set[int], current_day: int) -> int:
    """Jours complétés d'affilée, en finissant aujourd'hui ou hier."""
    day = current_day if current_day in completed_days else current_day - 1
    count = 0
    while day in completed_days:
        count += 1
        day -= 1
    return count


class CombatSerializer(serializers.ModelSerializer):
    current_day = serializers.SerializerMethodField()
    days_completed = serializers.SerializerMethodField()
    streak = serializers.SerializerMethodField()
    days = serializers.SerializerMethodField()

    class Meta:
        model = Combat
        fields = [
            'id', 'category', 'title', 'intention', 'duration_days', 'started_on',
            'status', 'profile', 'language', 'victory_at', 'testimony',
            'current_day', 'days_completed', 'streak', 'days', 'created_at',
        ]
        read_only_fields = ['status', 'victory_at', 'testimony', 'created_at']

    def _completed(self, obj) -> set[int]:
        cache = self.context.setdefault('_completed', {})
        if obj.pk not in cache:
            cache[obj.pk] = {d.day_number for d in obj.days.all() if d.completed_at}
        return cache[obj.pk]

    def get_current_day(self, obj) -> int:
        return obj.current_day()

    def get_days_completed(self, obj) -> int:
        return len(self._completed(obj))

    def get_streak(self, obj) -> int:
        return streak(self._completed(obj), obj.current_day())

    def get_days(self, obj) -> list[dict]:
        """Résumé jour par jour pour dessiner le chemin et la muraille."""
        generated = {d.day_number: d for d in obj.days.all()}
        current = obj.current_day()
        result = []
        for n in range(1, obj.duration_days + 1):
            d = generated.get(n)
            result.append({
                'day': n,
                'available': n <= current,
                'completed': bool(d and d.completed_at),
                'theme': d.content.get('theme') if d else None,
            })
        return result

    def validate_started_on(self, value):
        today = timezone.localdate()
        if (value - today).days > 1 or (today - value).days > 2:
            raise serializers.ValidationError("La date de début doit être aujourd'hui.")
        return value

    def validate(self, attrs):
        request = self.context['request']
        if self.instance is None:
            active = Combat.objects.filter(user=request.user,
                                           status=Combat.STATUS_ACTIVE).count()
            if active >= MAX_ACTIVE_COMBATS:
                raise serializers.ValidationError(
                    f'Tu as déjà {MAX_ACTIVE_COMBATS} combats en cours. '
                    'Termine ou abandonne-en un avant d\'en commencer un autre.')
        else:
            new = attrs.get('duration_days')
            if new is not None and new < self.instance.duration_days:
                raise serializers.ValidationError(
                    {'duration_days': 'La durée peut seulement être prolongée.'})
            attrs.pop('started_on', None)
            attrs.pop('category', None)
        return attrs


class CombatDaySerializer(serializers.ModelSerializer):
    day = serializers.IntegerField(source='day_number', read_only=True)
    steps = serializers.SerializerMethodField()
    completed = serializers.SerializerMethodField()

    class Meta:
        model = CombatDay
        fields = ['day', 'content', 'is_fallback', 'steps', 'completed', 'completed_at']

    def get_steps(self, obj) -> dict:
        return {s: bool(obj.steps.get(s)) for s in STEPS}

    def get_completed(self, obj) -> bool:
        return obj.completed_at is not None


class StepSerializer(serializers.Serializer):
    step = serializers.ChoiceField(choices=STEPS)
    done = serializers.BooleanField(default=True)


class VictorySerializer(serializers.Serializer):
    testimony = serializers.CharField(required=False, allow_blank=True, max_length=4000)


class JournalEntrySerializer(serializers.ModelSerializer):
    class Meta:
        model = JournalEntry
        fields = ['id', 'day_number', 'kind', 'text', 'created_at']
        read_only_fields = ['id', 'created_at']
