from django.contrib import admin

from .models import Combat, CombatDay, JournalEntry


class CombatDayInline(admin.TabularInline):
    model = CombatDay
    extra = 0
    fields = ['day_number', 'is_fallback', 'steps', 'completed_at']
    readonly_fields = fields


@admin.register(Combat)
class CombatAdmin(admin.ModelAdmin):
    list_display = ['title', 'user', 'category', 'duration_days', 'started_on', 'status']
    list_filter = ['status', 'category', 'duration_days', 'profile']
    search_fields = ['title', 'user__email']
    inlines = [CombatDayInline]


@admin.register(JournalEntry)
class JournalEntryAdmin(admin.ModelAdmin):
    list_display = ['combat', 'kind', 'day_number', 'created_at']
    list_filter = ['kind']
