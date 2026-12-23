package com.visiontech.jericho

import android.app.WallpaperManager
import android.content.ComponentName
import android.content.Intent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity : lecture de la prière en arrière-plan et sur l'écran verrouillé.
class MainActivity : AudioServiceActivity() {
    private var widgetChannel: MethodChannel? = null
    private var launchRoute: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        launchRoute = intent?.getStringExtra(JerichoWidget.EXTRA_ROUTE)
        intent?.removeExtra(JerichoWidget.EXTRA_ROUTE)
        widgetChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jericho/widget").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        JerichoWidget.save(applicationContext, call.arguments as String)
                        result.success(null)
                    }
                    "takeLaunchRoute" -> {
                        result.success(launchRoute)
                        launchRoute = null
                    }
                    "setWallpaper" -> result.success(openWallpaperPreview())
                    else -> result.notImplemented()
                }
            }
        }
    }

    /** Aperçu système du fond d'écran animé, avec son bouton « Définir ». */
    private fun openWallpaperPreview(): Boolean {
        val preview = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER)
            .putExtra(WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT, ComponentName(this, JerichoWallpaper::class.java))
        return runCatching { startActivity(preview); true }.getOrElse {
            runCatching { startActivity(Intent(WallpaperManager.ACTION_LIVE_WALLPAPER_CHOOSER)); true }.getOrDefault(false)
        }
    }

    // Widget touché alors que l'app est déjà ouverte.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(JerichoWidget.EXTRA_ROUTE)?.let { widgetChannel?.invokeMethod("open", it) }
    }
}
