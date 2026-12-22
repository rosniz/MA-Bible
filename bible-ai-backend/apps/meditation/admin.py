from django.contrib import admin

from .models import MeditationMessage, MeditationSession


class MessageInline(admin.TabularInline):
    model = MeditationMessage
    extra = 0
    fields = ['role', 'text', 'created_at']
    readonly_fields = fields


@admin.register(MeditationSession)
class MeditationSessionAdmin(admin.ModelAdmin):
    list_display = ['title', 'user', 'source', 'updated_at']
    list_filter = ['source']
    search_fields = ['title', 'user__email']
    inlines = [MessageInline]
