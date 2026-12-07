package de.qbta.qbta_uhr

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * MethodChannel `de.qbta.uhr/platform` (Gegenstück:
 * lib/core/platform/android/android_bridge.dart).
 */
object QbtaPlatform {
    private const val CHANNEL = "de.qbta.uhr/platform"

    private class Binding(val channel: MethodChannel, val isMain: Boolean)

    private val bindings = mutableMapOf<FlutterEngine, Binding>()
    private var preview: MediaPlayer? = null

    fun attach(context: Context, engine: FlutterEngine, isMain: Boolean, activity: Activity?) {
        val app = context.applicationContext
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            try {
                handle(app, activity, call, result)
            } catch (e: Exception) {
                result.error("native", e.message, null)
            }
        }
        bindings[engine] = Binding(channel, isMain)
        Notifications.ensureChannels(app)
    }

    fun detach(engine: FlutterEngine) {
        bindings.remove(engine)?.channel?.setMethodCallHandler(null)
    }

    /** Benachrichtigt die Haupt-Engine, falls sie läuft. */
    fun notifyMain(method: String): Boolean {
        val main = bindings.values.firstOrNull { it.isMain } ?: return false
        main.channel.invokeMethod(method, null)
        return true
    }

    private fun handle(context: Context, activity: Activity?, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takePendingEvents" -> result.success(Store.takeEvents(context))
            "applySchedule" -> {
                val list = call.arguments as? List<*> ?: emptyList<Any>()
                Scheduler.apply(context, list.filterIsInstance<Map<*, *>>().map(Item::fromMap))
                result.success(null)
            }
            "updateOngoing" -> {
                Notifications.updateOngoing(context, JSONObject(call.arguments as Map<*, *>))
                result.success(null)
            }
            "setStrings" -> {
                Store.setStrings(context, call.arguments as Map<*, *>)
                Notifications.ensureChannels(context)
                result.success(null)
            }
            "dismiss" -> { RingingService.action(context, RingingService.ACTION_DISMISS); result.success(null) }
            "snooze" -> { RingingService.action(context, RingingService.ACTION_SNOOZE); result.success(null) }
            "addMinute" -> { RingingService.action(context, RingingService.ACTION_ADD_MINUTE); result.success(null) }
            "preview" -> {
                playPreview(context, call.argument<String>("soundId"))
                result.success(null)
            }
            "currentRinging" -> result.success(RingingService.current?.let(Json::toMap))
            "backgroundDone" -> { BackgroundRunner.done(); result.success(null) }
            "permissionStatus" -> result.success(permissionStatus(context))
            "requestNotificationPermission" -> {
                if (Build.VERSION.SDK_INT >= 33 && activity != null) {
                    ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
                }
                result.success(null)
            }
            "openSettings" -> {
                openSettings(context, activity, call.argument<String>("which") ?: "")
                result.success(null)
            }
            "setKeepScreenOn" -> {
                val on = call.argument<Boolean>("on") == true
                activity?.window?.let { if (on) it.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON) else it.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON) }
                result.success(null)
            }
            "systemAccentColor" -> result.success(
                if (Build.VERSION.SDK_INT >= 31) context.getColor(android.R.color.system_accent1_500) else null,
            )
            else -> result.notImplemented()
        }
    }

    private fun permissionStatus(context: Context): Map<String, Any> {
        val am = context.getSystemService(AlarmManager::class.java)
        val nm = context.getSystemService(NotificationManager::class.java)
        val pm = context.getSystemService(PowerManager::class.java)
        return mapOf(
            "notifications" to NotificationManagerCompat.from(context).areNotificationsEnabled(),
            "exactAlarms" to (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()),
            "fullScreenIntent" to (Build.VERSION.SDK_INT < 34 || nm.canUseFullScreenIntent()),
            "ignoringBatteryOptimizations" to pm.isIgnoringBatteryOptimizations(context.packageName),
            "manufacturer" to Build.MANUFACTURER,
        )
    }

    private fun openSettings(context: Context, activity: Activity?, which: String) {
        val pkg = Uri.parse("package:${context.packageName}")
        val intent = when (which) {
            "notifications" -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            "exactAlarms" -> if (Build.VERSION.SDK_INT >= 31) Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, pkg) else null
            "fullScreen" -> if (Build.VERSION.SDK_INT >= 34) Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, pkg) else null
            "battery" -> Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
            else -> null
        } ?: Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg)
        val starter = activity ?: context
        if (activity == null) intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        runCatching { starter.startActivity(intent) }.onFailure {
            starter.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }
    }

    private fun playPreview(context: Context, soundId: String?) {
        preview?.runCatching { stop(); release() }
        preview = null
        if (soundId == null) return
        val mp = SoundSource.open(context, soundId) ?: return
        mp.setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
        mp.setOnPreparedListener { it.start() }
        mp.setOnCompletionListener { it.release(); if (preview === it) preview = null }
        mp.prepareAsync()
        preview = mp
    }
}
