package de.qbta.qbta_uhr

import android.content.BroadcastReceiver
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Bringt Ereignisse zu Flutter.
 *
 * Läuft die App, wird die Haupt-Engine direkt benachrichtigt. Sonst startet
 * eine kurzlebige Hintergrund-Engine (`backgroundMain`), die die
 * Warteschlange abarbeitet, neu plant und sich dann beendet.
 */
object BackgroundRunner {
    private val main = Handler(Looper.getMainLooper())
    private var engine: FlutterEngine? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private val pending = mutableListOf<BroadcastReceiver.PendingResult>()
    private const val TIMEOUT_MS = 9_000L
    private val timeout = Runnable { done() }

    fun notifyFlutter(context: Context, result: BroadcastReceiver.PendingResult?, systemChanged: Boolean = false) {
        val app = context.applicationContext
        main.post {
            if (QbtaPlatform.notifyMain(if (systemChanged) "systemChanged" else "eventsAvailable")) {
                if (systemChanged) QbtaPlatform.notifyMain("eventsAvailable")
                result?.finish()
                return@post
            }
            result?.let { pending.add(it) }
            if (engine != null) return@post
            start(app)
        }
    }

    private fun start(context: Context) {
        val pm = context.getSystemService(PowerManager::class.java)
        wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "qbta:background").apply { acquire(TIMEOUT_MS + 1_000) }
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context)
        loader.ensureInitializationCompleteAsync(context, null, main) {
            val e = FlutterEngine(context)
            engine = e
            QbtaPlatform.attach(context, e, isMain = false, activity = null)
            e.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "backgroundMain"),
            )
        }
        main.postDelayed(timeout, TIMEOUT_MS)
    }

    /** Von Flutter (`backgroundDone`) oder per Zeitüberschreitung. */
    fun done() {
        main.post {
            main.removeCallbacks(timeout)
            engine?.let {
                QbtaPlatform.detach(it)
                it.destroy()
            }
            engine = null
            pending.forEach { runCatching { it.finish() } }
            pending.clear()
            wakeLock?.takeIf { it.isHeld }?.release()
            wakeLock = null
        }
    }
}
