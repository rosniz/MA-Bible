package com.visiontech.jericho

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews

/**
 * Widget d'écran d'accueil : le verset du jour et le combat en cours.
 * Les données (14 jours d'avance) sont préparées par l'app Flutter
 * (home_widget_sync.dart) et rangées dans les préférences.
 */
class JerichoWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, build(context, it)) }
        manager.notifyAppWidgetViewDataChanged(ids, R.id.verse_flipper)
    }

    companion object {
        const val EXTRA_ROUTE = "jericho_route"

        fun save(context: Context, json: String) {
            VerseData.save(context, json)
            refresh(context)
        }

        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, JerichoWidget::class.java))
            ids.forEach { manager.updateAppWidget(it, build(context, it)) }
            manager.notifyAppWidgetViewDataChanged(ids, R.id.verse_flipper)
        }

        private fun openApp(context: Context, route: String, code: Int, mutable: Boolean = false): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                putExtra(EXTRA_ROUTE, route)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val mode = if (mutable) PendingIntent.FLAG_MUTABLE else PendingIntent.FLAG_IMMUTABLE
            return PendingIntent.getActivity(context, code, intent, PendingIntent.FLAG_UPDATE_CURRENT or mode)
        }

        private fun shortcuts(context: Context, views: RemoteViews, pray: String) {
            views.setOnClickPendingIntent(R.id.sc_meditate, openApp(context, "/meditate", 10))
            views.setOnClickPendingIntent(R.id.sc_pray, openApp(context, pray, 11))
            views.setOnClickPendingIntent(R.id.sc_combats, openApp(context, "/combats", 12))
            views.setOnClickPendingIntent(R.id.sc_bible, openApp(context, "/bible", 13))
        }

        /**
         * Deux tailles : compacte (verset et combat) et grande (combat, raccourcis, verset).
         * Android 12+ choisit seul selon la place ; avant, la version compacte.
         */
        fun build(context: Context, widgetId: Int): RemoteViews {
            val compact = fill(context, widgetId, RemoteViews(context.packageName, R.layout.jericho_widget), false)
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return compact
            val large = fill(context, widgetId, RemoteViews(context.packageName, R.layout.jericho_widget_large), true)
            return RemoteViews(mapOf(SizeF(180f, 100f) to compact, SizeF(240f, 250f) to large))
        }

        private fun fill(context: Context, widgetId: Int, views: RemoteViews, large: Boolean): RemoteViews {
            // Versets qui défilent tout seuls (toutes les 10 s).
            val service = Intent(context, JerichoVerseService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                putExtra(JerichoVerseService.EXTRA_LARGE, large)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.verse_flipper, service)
            views.setEmptyView(R.id.verse_flipper, R.id.verse_empty)
            views.setPendingIntentTemplate(R.id.verse_flipper, openApp(context, "/today", 1, mutable = true))
            views.setOnClickPendingIntent(R.id.verse_empty, openApp(context, "/today", 3))
            views.setViewVisibility(R.id.combat_area, View.GONE)

            var pray = "/today"
            val data = VerseData.load(context)
            if (data == null) {
                if (large) shortcuts(context, views, pray)
                return views
            }
            views.setTextViewText(R.id.label, data.optString("label"))
            val day = VerseData.todayEntry(data)
            val today = VerseData.today()

            val combat = data.optJSONObject("combat")
            if (combat != null && day != null && day.has("day")) {
                val n = day.getInt("day")
                val duration = combat.optInt("duration", 1)
                val done = combat.optString("doneDate") == today
                views.setViewVisibility(R.id.combat_area, View.VISIBLE)
                views.setTextViewText(R.id.combat_title, combat.optString("title"))
                views.setTextViewText(R.id.combat_day, day.optString("dayText"))
                views.setProgressBar(R.id.combat_progress, duration, combat.optInt("completed"), false)
                views.setTextViewText(R.id.combat_done, data.optString("done"))
                views.setTextViewText(R.id.combat_pray, data.optString("pray"))
                views.setViewVisibility(R.id.combat_done, if (done) View.VISIBLE else View.GONE)
                views.setViewVisibility(R.id.combat_pray, if (done) View.GONE else View.VISIBLE)
                val id = combat.getInt("id")
                views.setOnClickPendingIntent(R.id.combat_area, openApp(context, "/combat/$id/day/$n", 2))
                pray = "/combat/$id/day/$n/pray"
            }
            if (large) shortcuts(context, views, pray)
            return views
        }
    }
}
