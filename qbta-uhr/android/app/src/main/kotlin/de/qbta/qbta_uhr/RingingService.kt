package de.qbta.qbta_uhr

import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.ServiceCompat
import org.json.JSONObject
import java.io.File

/**
 * Klingelt im Vordergrund – unabhängig davon, ob Flutter läuft.
 *
 * Ton über den Alarm-Audiostream (AK-W5), ansteigende Lautstärke,
 * Vibration, WakeLock, automatisches Verstummen sowie Vollbild-Benachrichtigung,
 * die `RingingActivity` (Weckbildschirm) öffnet.
 */
class RingingService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private var focus: AudioFocusRequest? = null
    private var item: Item? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_RING -> intent.getStringExtra(EXTRA_ITEM)?.let { ring(Item(JSONObject(it))) }
            ACTION_DISMISS -> finishWith { dismiss(it) }
            ACTION_SNOOZE -> finishWith { snooze(it) }
            ACTION_ADD_MINUTE -> finishWith { addMinute(it) }
            ACTION_SILENCE -> finishWith { silence(it) }
            else -> if (item == null) stopSelf()
        }
        return START_NOT_STICKY
    }

    private fun ring(newItem: Item) {
        // Klingelt bereits etwas, gilt es als beendet (nicht stillschweigend).
        item?.let { if (it.key != newItem.key) Store.enqueue(this, Events.create(dismissType(it), it.id)) }
        stopSound()
        item = newItem
        current = newItem.json

        val fullScreen = PendingIntent.getActivity(
            this, 0,
            Intent(this, RingingActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_USER_ACTION),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val actions = if (newItem.isAlarm) {
            listOf(
                Store.string(this, "snooze", "Snooze") to selfIntent(ACTION_SNOOZE),
                Store.string(this, "dismiss", "Dismiss") to selfIntent(ACTION_DISMISS),
            )
        } else {
            listOf(
                Store.string(this, "addMinute", "+1:00") to selfIntent(ACTION_ADD_MINUTE),
                Store.string(this, "stop", "Stop") to selfIntent(ACTION_DISMISS),
            )
        }
        val notification = Notifications.ringing(this, newItem, fullScreen, actions)
        val type = if (Build.VERSION.SDK_INT >= 34) ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED else 0
        ServiceCompat.startForeground(this, Notifications.ID_RINGING, notification, type)

        val pm = getSystemService(PowerManager::class.java)
        wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "qbta:ringing").apply {
            acquire(maxOf(1, newItem.silenceAfterMinutes.takeIf { it > 0 } ?: 60) * 60_000L + 10_000L)
        }
        playSound(newItem)
        if (newItem.vibrate) vibrate()
        if (newItem.silenceAfterMinutes > 0) {
            handler.postDelayed({ startService(selfIntentRaw(ACTION_SILENCE)) }, newItem.silenceAfterMinutes * 60_000L)
        }
        // Läuft die App sichtbar, sofort den Weckbildschirm zeigen (sonst
        // übernimmt die Vollbild-Benachrichtigung).
        if (MainActivity.isResumed) {
            startActivity(Intent(this, RingingActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
    }

    // ------------------------------------------------------------- Aktionen

    private fun finishWith(action: (Item) -> Unit) {
        item?.let(action)
        item = null
        current = null
        stopSound()
        RingingActivity.finishAll(this)
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
        BackgroundRunner.notifyFlutter(this, null)
    }

    private fun dismissType(it: Item) = if (it.isAlarm) "alarmDismissed" else "timerDismissed"

    private fun dismiss(it: Item) = Store.enqueue(this, Events.create(dismissType(it), it.id))

    private fun snooze(it: Item) {
        if (!it.isAlarm) return dismiss(it)
        val until = System.currentTimeMillis() + maxOf(1, it.snoozeMinutes) * 60_000L
        Store.enqueue(this, Events.create("alarmSnoozed", it.id, untilUtcMs = until))
        // Sofort nativ planen – der Wecker klingelt erneut, auch wenn Flutter
        // bis dahin nicht läuft.
        Scheduler.add(this, it.withTrigger(until))
    }

    private fun addMinute(it: Item) {
        if (it.isAlarm) return snooze(it)
        Store.enqueue(this, Events.create("timerAddMinute", it.id))
        Scheduler.add(this, it.withTrigger(System.currentTimeMillis() + 60_000L))
    }

    private fun silence(it: Item) {
        dismiss(it)
        Notifications.showMissed(this, it)
    }

    // ---------------------------------------------------------------- Ton

    private fun playSound(item: Item) {
        val attrs = AudioAttributes.Builder()
            .setUsage(if (item.isAlarm) AudioAttributes.USAGE_ALARM else AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val am = getSystemService(AudioManager::class.java)
        focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT).setAudioAttributes(attrs).build().also {
            am.requestAudioFocus(it)
        }
        val mp = SoundSource.open(this, item.soundId) ?: return
        mp.setAudioAttributes(attrs)
        mp.isLooping = true
        val target = item.volume.toFloat().coerceIn(0f, 1f)
        mp.setOnPreparedListener {
            if (item.gradualVolumeSeconds > 0) {
                val steps = 30
                var step = 0
                mp.setVolume(target / steps, target / steps)
                val r = object : Runnable {
                    override fun run() {
                        step++
                        val v = target * step / steps
                        runCatching { mp.setVolume(v, v) }
                        if (step < steps) handler.postDelayed(this, item.gradualVolumeSeconds * 1000L / steps)
                    }
                }
                handler.postDelayed(r, item.gradualVolumeSeconds * 1000L / steps)
            } else {
                mp.setVolume(target, target)
            }
            it.start()
        }
        mp.prepareAsync()
        player = mp
    }

    private fun vibrate() {
        val v = if (Build.VERSION.SDK_INT >= 31) {
            getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Vibrator::class.java)
        }
        val effect = VibrationEffect.createWaveform(longArrayOf(0, 600, 400), 0)
        if (Build.VERSION.SDK_INT >= 33) {
            v.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_ALARM))
        } else {
            @Suppress("DEPRECATION")
            v.vibrate(effect, AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build())
        }
    }

    private fun stopSound() {
        handler.removeCallbacksAndMessages(null)
        player?.runCatching { stop(); release() }
        player = null
        focus?.let { getSystemService(AudioManager::class.java).abandonAudioFocusRequest(it) }
        focus = null
        val v = if (Build.VERSION.SDK_INT >= 31) {
            getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Vibrator::class.java)
        }
        v.cancel()
        wakeLock?.takeIf { it.isHeld }?.release()
        wakeLock = null
    }

    override fun onDestroy() {
        stopSound()
        current = null
        super.onDestroy()
    }

    private fun selfIntentRaw(action: String) = Intent(this, RingingService::class.java).setAction(action)

    private fun selfIntent(action: String): PendingIntent =
        PendingIntent.getService(this, action.hashCode(), selfIntentRaw(action), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)

    companion object {
        const val ACTION_RING = "de.qbta.uhr.RING"
        const val ACTION_DISMISS = "de.qbta.uhr.DISMISS"
        const val ACTION_SNOOZE = "de.qbta.uhr.SNOOZE"
        const val ACTION_ADD_MINUTE = "de.qbta.uhr.ADD_MINUTE"
        const val ACTION_SILENCE = "de.qbta.uhr.SILENCE"
        private const val EXTRA_ITEM = "item"

        /** Aktuell klingelndes Element (für den Weckbildschirm). */
        @Volatile
        var current: JSONObject? = null
            private set

        fun start(context: Context, item: Item) {
            val i = Intent(context, RingingService::class.java).setAction(ACTION_RING).putExtra(EXTRA_ITEM, item.json.toString())
            context.startForegroundService(i)
        }

        fun action(context: Context, action: String) {
            if (current == null) return
            context.startService(Intent(context, RingingService::class.java).setAction(action))
        }
    }
}

/** Öffnet gebündelte Klänge (Flutter-Assets) bzw. eigene Dateien. */
object SoundSource {
    private val builtin = mapOf(
        "morgenrot" to "assets/sounds/morgenrot.wav",
        "lichtung" to "assets/sounds/lichtung.wav",
        "glockenspiel" to "assets/sounds/glockenspiel.wav",
        "puls" to "assets/sounds/puls.wav",
        "kuechenuhr" to "assets/sounds/kuechenuhr.wav",
        "tiefsee" to "assets/sounds/tiefsee.wav",
    )

    fun open(context: Context, soundId: String): MediaPlayer? {
        if (soundId == "silent") return null
        val mp = MediaPlayer()
        try {
            val file = soundId.removePrefix("file:").takeIf { soundId.startsWith("file:") }?.let(::File)
            if (file != null && file.exists()) {
                mp.setDataSource(file.path)
            } else {
                val name = soundId.removePrefix("builtin:").takeIf { it in builtin } ?: "morgenrot"
                // Flutter legt Assets unter "flutter_assets/" im APK ab.
                context.assets.openFd("flutter_assets/" + builtin.getValue(name)).use { mp.setDataSource(it.fileDescriptor, it.startOffset, it.length) }
            }
        } catch (e: Exception) {
            mp.release()
            return null
        }
        return mp
    }
}
