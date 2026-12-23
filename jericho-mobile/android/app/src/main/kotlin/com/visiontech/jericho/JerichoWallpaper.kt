package com.visiontech.jericho

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.service.wallpaper.WallpaperService
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.view.SurfaceHolder

/**
 * Fond d'écran animé : les versets défilent, sur l'écran verrouillé comme sur l'écran d'accueil.
 * Rien ne tourne quand l'écran est éteint ou caché ; on ne redessine que pendant le fondu.
 */
class JerichoWallpaper : WallpaperService() {

    override fun onCreateEngine(): Engine = VerseEngine()

    private inner class VerseEngine : Engine() {
        private val handler = Handler(Looper.getMainLooper())
        private var verses: List<Verse> = emptyList()
        private var index = 0
        private var previous = -1
        private var fadeStart = 0L
        private var lastChange = 0L
        private var visible = false
        private var width = 0
        private var height = 0

        private val serif: Typeface = runCatching {
            Typeface.createFromAsset(assets, "flutter_assets/assets/fonts/Fraunces-Variable.ttf")
        }.getOrDefault(Typeface.SERIF)
        private val sans: Typeface = runCatching {
            Typeface.createFromAsset(assets, "flutter_assets/assets/fonts/Inter-Variable.ttf")
        }.getOrDefault(Typeface.SANS_SERIF)
        private val mark: Bitmap? = runCatching { BitmapFactory.decodeResource(resources, R.drawable.splash_logo) }.getOrNull()
        private val dawn: Bitmap? = runCatching { BitmapFactory.decodeResource(resources, R.drawable.wallpaper_dawn) }.getOrNull()
        private val dawnPaint = Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG)
        private val fadePaint = Paint()
        private var dawnSrc = Rect()
        private var dawnDst = RectF()

        private val bgPaint = Paint()
        private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG)
        private val markPaint = Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG)
        private val textPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(0xF3, 0xEF, 0xE6)
            typeface = serif
            if (Build.VERSION.SDK_INT >= 26) fontVariationSettings = "'wght' 420"
        }
        private val refPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.rgb(0xF2, 0xB5, 0x44)
            typeface = sans
            letterSpacing = 0.08f
            if (Build.VERSION.SDK_INT >= 26) fontVariationSettings = "'wght' 600"
        }
        private val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb(0x66, 0xF2, 0xB5, 0x44) }

        private val next = Runnable { advance() }
        private val frame = Runnable { draw() }

        override fun onVisibilityChanged(isVisible: Boolean) {
            visible = isVisible
            handler.removeCallbacks(next)
            handler.removeCallbacks(frame)
            if (!isVisible) return
            verses = VerseData.rotation(this@JerichoWallpaper)
            if (index >= verses.size) index = 0
            // Un nouveau verset à chaque fois qu'on rallume l'écran (si le précédent a eu le temps d'être lu).
            if (lastChange != 0L && SystemClock.uptimeMillis() - lastChange > 8_000) advance() else {
                if (lastChange == 0L) lastChange = SystemClock.uptimeMillis()
                draw()
                handler.postDelayed(next, INTERVAL)
            }
        }

        override fun onSurfaceChanged(holder: SurfaceHolder, format: Int, w: Int, h: Int) {
            super.onSurfaceChanged(holder, format, w, h)
            width = w; height = h
            bgPaint.shader = LinearGradient(0f, 0f, 0f, h.toFloat(),
                intArrayOf(Color.rgb(5, 6, 24), Color.rgb(14, 15, 26), Color.rgb(30, 26, 52)),
                floatArrayOf(0f, 0.55f, 1f), Shader.TileMode.CLAMP)
            glowPaint.shader = RadialGradient(w / 2f, h * 1.02f, w * 0.95f,
                intArrayOf(Color.argb(0x70, 0xF2, 0xB5, 0x44), Color.argb(0x18, 0xF2, 0xB5, 0x44), Color.TRANSPARENT),
                floatArrayOf(0f, 0.55f, 1f), Shader.TileMode.CLAMP)
            // Les collines à l'aube occupent le bas de l'écran, recadrées pour couvrir la largeur.
            dawn?.let {
                val dstH = h * 0.40f
                val scale = maxOf(w / it.width.toFloat(), dstH / it.height)
                val srcW = (w / scale).toInt().coerceAtMost(it.width)
                val srcH = (dstH / scale).toInt().coerceAtMost(it.height)
                val left = (it.width - srcW) / 2
                dawnSrc = Rect(left, it.height - srcH, left + srcW, it.height)
                dawnDst = RectF(0f, h - dstH, w.toFloat(), h.toFloat())
                fadePaint.shader = LinearGradient(0f, h - dstH, 0f, h - dstH * 0.55f,
                    Color.rgb(14, 15, 26), Color.TRANSPARENT, Shader.TileMode.CLAMP)
            }
            draw()
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder) {
            visible = false
            handler.removeCallbacks(next)
            handler.removeCallbacks(frame)
            super.onSurfaceDestroyed(holder)
        }

        private fun advance() {
            handler.removeCallbacks(next)
            if (verses.size > 1) {
                previous = index
                index = (index + 1) % verses.size
                fadeStart = SystemClock.uptimeMillis()
            }
            lastChange = SystemClock.uptimeMillis()
            draw()
            if (visible) handler.postDelayed(next, INTERVAL)
        }

        private fun draw() {
            if (width == 0 || height == 0) return
            val holder = surfaceHolder
            val canvas = runCatching { holder.lockCanvas() }.getOrNull() ?: return
            try {
                canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), bgPaint)
                canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), glowPaint)
                dawn?.let {
                    canvas.drawBitmap(it, dawnSrc, dawnDst, dawnPaint)
                    canvas.drawRect(dawnDst, fadePaint)
                }
                val t = if (previous < 0) 1f else ((SystemClock.uptimeMillis() - fadeStart) / FADE.toFloat()).coerceIn(0f, 1f)
                if (t < 1f && previous in verses.indices) drawVerse(canvas, verses[previous], 1f - t, -t)
                val current = verses.getOrNull(index) ?: Verse(getString(R.string.widget_empty), "")
                drawVerse(canvas, current, t, 1f - t)
                if (t < 1f && visible) handler.postDelayed(frame, 16) else previous = -1
            } finally {
                holder.unlockCanvasAndPost(canvas)
            }
        }

        /** Le verset sous l'horloge de l'écran verrouillé, légèrement décalé pendant le fondu. */
        private fun drawVerse(canvas: Canvas, verse: Verse, alpha: Float, shift: Float) {
            val textWidth = (width * 0.80f).toInt()
            var size = width * 0.060f
            var layout: StaticLayout
            val quoted = "« ${verse.text} »"
            while (true) {
                textPaint.textSize = size
                layout = StaticLayout.Builder.obtain(quoted, 0, quoted.length, textPaint, textWidth)
                    .setAlignment(Layout.Alignment.ALIGN_CENTER)
                    .setLineSpacing(0f, 1.18f)
                    .build()
                if (layout.height <= height * 0.24f || size < width * 0.038f) break
                size *= 0.92f
            }
            refPaint.textSize = width * 0.034f
            val markSize = width * 0.11f
            val gap = width * 0.05f
            val block = markSize + gap + layout.height + gap + refPaint.textSize
            val top = height * 0.50f - block / 2f + shift * height * 0.02f
            val a = (alpha * 255).toInt().coerceIn(0, 255)

            mark?.let {
                markPaint.alpha = a
                val left = (width - markSize) / 2f
                canvas.drawBitmap(it, Rect(0, 0, it.width, it.height), RectF(left, top, left + markSize, top + markSize), markPaint)
            }
            canvas.save()
            canvas.translate((width - textWidth) / 2f, top + markSize + gap)
            textPaint.alpha = a
            layout.draw(canvas)
            canvas.restore()
            if (verse.ref.isNotEmpty()) {
                val y = top + markSize + gap + layout.height + gap
                linePaint.alpha = (a * 0.4f).toInt()
                canvas.drawRect(width / 2f - width * 0.04f, y - gap * 0.55f, width / 2f + width * 0.04f, y - gap * 0.55f + 2f, linePaint)
                refPaint.alpha = a
                val ref = verse.ref.uppercase()
                canvas.drawText(ref, (width - refPaint.measureText(ref)) / 2f, y + refPaint.textSize * 0.8f, refPaint)
            }
        }
    }

    private companion object {
        const val INTERVAL = 20_000L
        const val FADE = 900L
    }
}
