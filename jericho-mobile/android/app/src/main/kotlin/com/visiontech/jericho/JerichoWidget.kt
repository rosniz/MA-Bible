package com.visiontech.jericho

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Widget d'écran d'accueil : le verset du jour et le combat en cours.
 * Les données (14 jours d'avance) sont préparées par l'app Flutter
 * (home_widget_sync.dart) et rangées dans les préférences.
 */
class JerichoWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { manager.updateAppWidget(it, build(context)) }
    }

    companion object {
        const val EXTRA_ROUTE = "jericho_route"
        private const val PREFS = "jericho_widget"
        private const val KEY = "data"

        fun save(context: Context, json: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).apply()
            refresh(context)
        }

        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, JerichoWidget::class.java))
            ids.forEach { manager.updateAppWidget(it, build(context)) }
        }

        private fun openApp(context: Context, route: String, code: Int): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                putExtra(EXTRA_ROUTE, route)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            return PendingIntent.getActivity(
                context, code, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        fun build(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.jericho_widget)
            val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null)
            val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

            views.setOnClickPendingIntent(R.id.verse_area, openApp(context, "/today", 1))
            views.setViewVisibility(R.id.combat_area, View.GONE)

            val data = raw?.let { runCatching { JSONObject(it) }.getOrNull() }
            if (data == null) {
                views.setTextViewText(R.id.verse_text, context.getString(R.string.widget_empty))
                views.setTextViewText(R.id.verse_ref, "")
                return views
            }
            views.setTextViewText(R.id.label, data.optString("label"))

            val days = data.optJSONArray("days")
            var day: JSONObject? = null
            if (days != null) for (i in 0 until days.length()) {
                val d = days.getJSONObject(i)
                if (d.optString("date") == today) { day = d; break }
            }
            if (day == null || !day.has("text")) {
                views.setTextViewText(R.id.verse_text, context.getString(R.string.widget_empty))
                views.setTextViewText(R.id.verse_ref, "")
            } else {
                views.setTextViewText(R.id.verse_text, "« " + day.getString("text") + " »")
                views.setTextViewText(R.id.verse_ref, day.optString("ref"))
            }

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
            }
            return views
        }
    }
}
