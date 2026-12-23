package com.visiontech.jericho

import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import android.widget.RemoteViewsService

/** Fournit les versets qui défilent dans le widget. */
class JerichoVerseService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory = Factory(applicationContext)

    private class Factory(private val context: Context) : RemoteViewsFactory {
        private var verses: List<Verse> = emptyList()

        override fun onCreate() {}
        override fun onDataSetChanged() { verses = VerseData.rotation(context) }
        override fun onDestroy() {}
        override fun getCount() = verses.size
        override fun getLoadingView(): RemoteViews? = null
        override fun getViewTypeCount() = 1
        override fun getItemId(position: Int) = position.toLong()
        override fun hasStableIds() = true

        override fun getViewAt(position: Int): RemoteViews {
            val v = verses.getOrNull(position) ?: return RemoteViews(context.packageName, R.layout.widget_verse_item)
            return RemoteViews(context.packageName, R.layout.widget_verse_item).apply {
                setTextViewText(R.id.item_text, "« ${v.text} »")
                setTextViewText(R.id.item_ref, v.ref)
                setOnClickFillInIntent(R.id.item_root, Intent())
            }
        }
    }
}
