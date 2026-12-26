from django.db import models


class Devotion(models.Model):
    """Le rendez-vous du matin ou du soir d'un jour : le même pour tout le monde,
    généré une seule fois par langue et par durée."""
    SLOT_CHOICES = [('morning', 'Matin'), ('evening', 'Soir')]
    LENGTH_CHOICES = [('short', 'Court'), ('full', 'Complet')]

    date = models.DateField()
    slot = models.CharField(max_length=8, choices=SLOT_CHOICES)
    language = models.CharField(max_length=2, default='fr')
    length = models.CharField(max_length=5, choices=LENGTH_CHOICES, default='full')
    content = models.JSONField(default=dict)
    is_fallback = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-date', 'slot']
        constraints = [
            models.UniqueConstraint(fields=['date', 'slot', 'language', 'length'], name='unique_devotion'),
        ]

    def __str__(self):
        return f'{self.date} {self.slot} {self.language} {self.length}'


class DevotionAudio(models.Model):
    """Le rendez-vous lu à voix haute (MP3), avec le début de chaque partie."""
    VOICE_CHOICES = [('female', 'Voix féminine'), ('male', 'Voix masculine')]

    devotion = models.ForeignKey(Devotion, on_delete=models.CASCADE, related_name='audios')
    voice = models.CharField(max_length=8, choices=VOICE_CHOICES, default='female')
    mp3 = models.BinaryField()
    parts = models.JSONField(default=list)
    duration_ms = models.PositiveIntegerField()
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['devotion', 'voice'], name='unique_devotion_voice')]

    def __str__(self):
        return f'{self.devotion} — {self.voice}'
