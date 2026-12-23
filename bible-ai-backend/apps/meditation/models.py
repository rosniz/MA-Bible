"""
Méditations guidées : une conversation avec l'IA autour d'un passage,
d'un combat en cours ou d'une situation de vie.
"""
from django.conf import settings
from django.db import models


class MeditationSession(models.Model):
    SOURCE_CHOICES = [('verse', 'Passage'), ('combat', 'Combat'), ('free', 'Libre')]

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
                             related_name='meditations')
    title = models.CharField('titre', max_length=120, blank=True)
    source = models.CharField(max_length=8, choices=SOURCE_CHOICES, default='free')
    # Passage médité (référence résolue dans la base) ou combat lié.
    passage = models.JSONField(null=True, blank=True)
    combat = models.ForeignKey('combats.Combat', null=True, blank=True,
                               on_delete=models.SET_NULL, related_name='meditations')
    profile = models.CharField(max_length=12, default='adult')
    language = models.CharField(max_length=2, default='fr')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-updated_at']

    def __str__(self):
        return f'{self.user} — {self.title or self.pk}'


class MeditationMessage(models.Model):
    ROLE_CHOICES = [('user', 'Utilisateur'), ('assistant', 'Guide')]

    session = models.ForeignKey(MeditationSession, on_delete=models.CASCADE,
                                related_name='messages')
    role = models.CharField(max_length=10, choices=ROLE_CHOICES)
    text = models.TextField(max_length=6000)
    verses = models.JSONField(default=list, blank=True)
    suggestions = models.JSONField(default=list, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['created_at', 'id']


class GuestUsage(models.Model):
    """Messages envoyés au guide sans compte, par jour (clé : téléphone ou adresse IP hachée)."""
    key = models.CharField(max_length=80)
    day = models.DateField()
    count = models.PositiveSmallIntegerField(default=0)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['key', 'day'], name='unique_guest_usage')]
