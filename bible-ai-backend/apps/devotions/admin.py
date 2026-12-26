from django.contrib import admin

from .models import Devotion, DevotionAudio


@admin.register(Devotion)
class DevotionAdmin(admin.ModelAdmin):
    list_display = ('date', 'slot', 'language', 'length', 'is_fallback', 'created_at')
    list_filter = ('slot', 'language', 'length', 'is_fallback')


@admin.register(DevotionAudio)
class DevotionAudioAdmin(admin.ModelAdmin):
    list_display = ('devotion', 'voice', 'duration_ms', 'created_at')
    exclude = ('mp3',)
