package com.example.week5_offline_notes

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Menyediakan kanal keamanan untuk memasang atau melepas FLAG_SECURE.
 *
 * FLAG_SECURE mencegah screenshot dan penyertaan isi layar pada recorder.
 * Layar yang memuat catatan pribadi atau percakapan asisten memakainya selama
 * layar tersebut aktif.
 */
class MainActivity : FlutterActivity() {
    private val securityChannel = "com.example.week5_offline_notes/security"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            securityChannel,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "setSecure" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    if (enabled) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }
}
