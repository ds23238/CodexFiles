package de.qbta.qbta_uhr

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Bundle
import android.view.KeyEvent
import android.view.WindowManager
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/** Haupt-Activity der App. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        QbtaPlatform.attach(this, flutterEngine, isMain = true, activity = this)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        QbtaPlatform.detach(flutterEngine)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleTab(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleTab(intent)
    }

    private fun handleTab(intent: Intent?) {
        val tab = intent?.getIntExtra("tab", -1) ?: -1
        if (tab >= 0) {
            Store.enqueue(this, Events.create("openTab", tab))
            BackgroundRunner.notifyFlutter(this, null)
        }
    }

    override fun onResume() {
        super.onResume()
        isResumed = true
    }

    override fun onPause() {
        isResumed = false
        super.onPause()
    }

    companion object {
        @Volatile
        var isResumed = false
            private set
    }
}

/**
 * Weckbildschirm über dem Sperrbildschirm. Die Oberfläche ist Flutter
 * (`ringingMain`), Ton und Vibration kommen vom [RingingService].
 */
class RingingActivity : FlutterActivity() {
    private val finishReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = finish()
    }

    override fun getDartEntrypointFunctionName(): String = "ringingMain"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        QbtaPlatform.attach(this, flutterEngine, isMain = false, activity = this)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        QbtaPlatform.detach(flutterEngine)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        super.onCreate(savedInstanceState)
        ContextCompat.registerReceiver(this, finishReceiver, IntentFilter(ACTION_FINISH), ContextCompat.RECEIVER_NOT_EXPORTED)
        if (RingingService.current == null) finish()
    }

    override fun onDestroy() {
        runCatching { unregisterReceiver(finishReceiver) }
        super.onDestroy()
    }

    /** Lautstärketasten gemäß Einstellung. */
    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        if (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN) {
            val mode = RingingService.current?.optString("volumeButtons", "volume") ?: "volume"
            when (mode) {
                "snooze" -> { RingingService.action(this, RingingService.ACTION_SNOOZE); return true }
                "dismiss" -> { RingingService.action(this, RingingService.ACTION_DISMISS); return true }
            }
        }
        return super.onKeyDown(keyCode, event)
    }

    companion object {
        const val ACTION_FINISH = "de.qbta.uhr.FINISH_RINGING"

        fun finishAll(context: Context) {
            context.sendBroadcast(Intent(ACTION_FINISH).setPackage(context.packageName))
        }
    }
}
