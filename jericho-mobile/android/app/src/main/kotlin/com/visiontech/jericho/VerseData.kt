package com.visiontech.jericho

import android.content.Context
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class Verse(val text: String, val ref: String)

/** Lecture des données préparées par l'app Flutter (home_widget_sync.dart). */
object VerseData {
    private const val PREFS = "jericho_widget"
    private const val KEY = "data"

    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).apply()
    }

    fun load(context: Context): JSONObject? =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null)
            ?.let { runCatching { JSONObject(it) }.getOrNull() }

    fun today(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    /** Le jour courant dans la liste préparée d'avance (null si l'app n'a pas été ouverte depuis longtemps). */
    fun todayEntry(data: JSONObject): JSONObject? {
        val days = data.optJSONArray("days") ?: return null
        val today = today()
        for (i in 0 until days.length()) {
            val d = days.getJSONObject(i)
            if (d.optString("date") == today) return d
        }
        return null
    }

    /** Le verset du jour d'abord, puis les autres. */
    fun rotation(context: Context): List<Verse> {
        val data = load(context) ?: return emptyList()
        val out = mutableListOf<Verse>()
        todayEntry(data)?.let { d -> if (d.has("text")) out += Verse(d.getString("text"), d.optString("ref")) }
        val all = data.optJSONArray("rotation")
        if (all != null) for (i in 0 until all.length()) {
            val o = all.getJSONObject(i)
            val v = Verse(o.optString("text"), o.optString("ref"))
            if (v.text.isNotEmpty() && out.none { it.ref == v.ref }) out += v
        }
        return out
    }
}
