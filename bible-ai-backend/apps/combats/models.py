"""
Combats spirituels : un objectif suivi jour après jour (7, 21 ou 40 jours),
avec un contenu quotidien (verset, méditation, prière en 5 temps, action)
et un journal des signes jusqu'à la victoire.
"""
from datetime import date

from django.conf import settings
from django.db import models
from django.utils import timezone

from .catalog import CATEGORY_CHOICES

STEPS = ('verse', 'meditation', 'prayer', 'action')


class Combat(models.Model):
    DURATION_CHOICES = [(7, '7 jours'), (21, '21 jours'), (40, '40 jours')]
    STATUS_ACTIVE, STATUS_VICTORY, STATUS_ABANDONED = 'active', 'victory', 'abandoned'
    STATUS_CHOICES = [
        (STATUS_ACTIVE, 'En cours'),
        (STATUS_VICTORY, 'Victoire'),
        (STATUS_ABANDONED, 'Abandonné'),
    ]
    PROFILE_CHOICES = [
        ('child', 'Enfant'), ('youth', 'Jeune'), ('adult', 'Adulte'),
        ('family', 'Famille'), ('ministry', 'Ministère'),
    ]
    LANGUAGE_CHOICES = [('fr', 'Français'), ('en', 'English')]

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
                             related_name='combats')
    category = models.CharField('catégorie', max_length=32, choices=CATEGORY_CHOICES)
    title = models.CharField('titre', max_length=120)
    intention = models.TextField('intention', blank=True, max_length=1000)
    duration_days = models.PositiveSmallIntegerField('durée (jours)', choices=DURATION_CHOICES)
    started_on = models.DateField('début', default=date.today)
    status = models.CharField('statut', max_length=12, choices=STATUS_CHOICES,
                              default=STATUS_ACTIVE)
    profile = models.CharField('profil', max_length=12, choices=PROFILE_CHOICES,
                               default='adult')
    language = models.CharField('langue', max_length=2, choices=LANGUAGE_CHOICES,
                                default='fr')
    victory_at = models.DateTimeField('victoire le', null=True, blank=True)
    testimony = models.TextField('témoignage', blank=True, max_length=4000)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']
        indexes = [models.Index(fields=['user', 'status'])]

    def __str__(self):
        return f'{self.user} — {self.title}'

    def current_day(self, today=None) -> int:
        """Jour du combat aujourd'hui (1 au premier jour, plafonné à la durée)."""
        today = today or timezone.localdate()
        return max(1, min(self.duration_days, (today - self.started_on).days + 1))

    def declare_victory(self, testimony=''):
        self.status = self.STATUS_VICTORY
        self.victory_at = timezone.now()
        if testimony:
            self.testimony = testimony
        self.save(update_fields=['status', 'victory_at', 'testimony', 'updated_at'])


class CombatDay(models.Model):
    combat = models.ForeignKey(Combat, on_delete=models.CASCADE, related_name='days')
    day_number = models.PositiveSmallIntegerField('jour')
    content = models.JSONField('contenu')
    is_fallback = models.BooleanField(default=False)
    steps = models.JSONField('étapes faites', default=dict)
    completed_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['day_number']
        constraints = [models.UniqueConstraint(fields=['combat', 'day_number'],
                                               name='unique_combat_day')]

    def __str__(self):
        return f'{self.combat} — jour {self.day_number}'

    def set_step(self, step: str, done: bool):
        self.steps = {**self.steps, step: bool(done)}
        all_done = all(self.steps.get(s) for s in STEPS)
        if all_done and not self.completed_at:
            self.completed_at = timezone.now()
        elif not all_done:
            self.completed_at = None
        self.save(update_fields=['steps', 'completed_at'])


class JournalEntry(models.Model):
    KIND_CHOICES = [('sign', 'Signe'), ('progress', 'Avancée'), ('note', 'Note')]

    combat = models.ForeignKey(Combat, on_delete=models.CASCADE, related_name='journal')
    day_number = models.PositiveSmallIntegerField('jour', null=True, blank=True)
    kind = models.CharField(max_length=12, choices=KIND_CHOICES, default='note')
    text = models.TextField('texte', max_length=4000)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name_plural = 'journal entries'

    def __str__(self):
        return f'{self.combat} — {self.get_kind_display()}'


class PrayerAudio(models.Model):
    """La prière du jour lue à voix haute (MP3), avec le début de chaque partie."""
    VOICE_CHOICES = [('female', 'Voix féminine'), ('male', 'Voix masculine')]

    day = models.ForeignKey(CombatDay, on_delete=models.CASCADE, related_name='audios')
    voice = models.CharField(max_length=8, choices=VOICE_CHOICES, default='female')
    mp3 = models.BinaryField()
    parts = models.JSONField(default=list)
    duration_ms = models.PositiveIntegerField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['day', 'voice'], name='unique_day_voice')]

    def __str__(self):
        return f'{self.day} — {self.voice}'
