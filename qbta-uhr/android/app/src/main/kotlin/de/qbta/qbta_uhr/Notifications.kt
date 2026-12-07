package de.qbta.qbta_uhr

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.text.format.DateFormat
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.util.Date

/** Benachrichtigungskanäle und -inhalte. Texte kommen lokalisiert aus Flutter. */
object Notifications {
    const val CH_ALARM = "alarm_ringing"
    const val CH_UPCOMING = "alarm_upcoming"
    const val CH_MISSED = "alarm_missed"
    const val CH_TIMER_RUNNING = "timer_running"
    const val CH_TIMER_DONE = "timer_done"
    const val CH_STOPWATCH = "stopwatch"

    const val ID_RINGING = 1
    private const val ID_STOPWATCH = 3000

    fun upcomingId(alarmId: Int) = 10_000 + alarmId
    private fun missedId(key: String) = 20_000 + key.hashCode().and(0xFFFF)
    private fun timerId(id: Int) = 2000 + id

    private fun s(context: Context, key: String, fallback: String) = Store.string(context, key, fallback)

    fun ensureChannels(context: Context) {
        val nm = context.getSystemService(NotificationManager::class.java)
        fun ch(id: String, nameKey: String, fallback: String, importance: Int, silent: Boolean) =
            NotificationChannel(id, s(context, nameKey, fallback), importance).apply {
                if (silent) setSound(null, null)
                enableVibration(false)
                setShowBadge(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
        nm.createNotificationChannels(
            listOf(
                ch(CH_ALARM, "chAlarm", "Ringing alarms", NotificationManager.IMPORTANCE_HIGH, true),
                ch(CH_UPCOMING, "chUpcoming", "Upcoming alarms", NotificationManager.IMPORTANCE_LOW, true),
                ch(CH_MISSED, "chMissed", "Missed alarms", NotificationManager.IMPORTANCE_DEFAULT, false),
                ch(CH_TIMER_RUNNING, "chTimerRunning", "Running timers", NotificationManager.IMPORTANCE_LOW, true),
                ch(CH_TIMER_DONE, "chTimerDone", "Expired timers", NotificationManager.IMPORTANCE_HIGH, true),
                ch(CH_STOPWATCH, "chStopwatch", "Stopwatch", NotificationManager.IMPORTANCE_LOW, true),
            ),
        )
    }

    private fun nm(context: Context) = context.getSystemService(NotificationManager::class.java)

    fun cancel(context: Context, id: Int) = nm(context).cancel(id)

    private fun notify(context: Context, id: Int, n: Notification) {
        try {
            nm(context).notify(id, n)
        } catch (e: SecurityException) {
            // Benachrichtigungen nicht erlaubt.
        }
    }

    fun openAppIntent(context: Context, tab: Int): PendingIntent = PendingIntent.getActivity(
        context, 100 + tab,
        Intent(context, MainActivity::class.java).putExtra("tab", tab).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    fun eventIntent(context: Context, type: String, id: Int): PendingIntent = PendingIntent.getBroadcast(
        context, "$type:$id".hashCode(),
        Intent(context, ActionReceiver::class.java).setAction(ActionReceiver.ACTION_EVENT)
            .putExtra(ActionReceiver.EXTRA_TYPE, type).putExtra(ActionReceiver.EXTRA_ID, id),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun time(context: Context, ms: Long): String = DateFormat.getTimeFormat(context).format(Date(ms))

    // -------------------------------------------------- Bevorstehender Wecker

    fun showUpcoming(context: Context, item: Item) {
        val mark = "${item.id}:${item.alarmTimeUtcMs}"
        if (Store.noticeShown(context, mark)) return
        Store.markNotice(context, mark)
        ensureChannels(context)
        val skip = PendingIntent.getBroadcast(
            context, upcomingId(item.id),
            Intent(context, ActionReceiver::class.java).setAction(ActionReceiver.ACTION_SKIP)
                .putExtra(ActionReceiver.EXTRA_ID, item.id).putExtra(ActionReceiver.EXTRA_AT, item.alarmTimeUtcMs),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val n = NotificationCompat.Builder(context, CH_UPCOMING)
            .setSmallIcon(R.drawable.ic_stat_alarm)
            .setContentTitle(s(context, "upcomingAlarm", "Upcoming alarm"))
            .setContentText("${item.title} · ${time(context, item.alarmTimeUtcMs)}")
            .setContentIntent(openAppIntent(context, 0))
            .addAction(0, s(context, "dismissNow", "Dismiss now"), skip)
            .setOnlyAlertOnce(true)
            .setTimeoutAfter(maxOf(1L, item.alarmTimeUtcMs - System.currentTimeMillis()))
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .build()
        notify(context, upcomingId(item.id), n)
    }

    /** Entfernt Hinweise, die nicht mehr zur aktuellen Planung passen. */
    fun cancelStaleNotices(context: Context, items: List<Item>) {
        val valid = items.filter { it.isUpcomingNotice }.associate { it.id to it.alarmTimeUtcMs }
        for (sbn in nm(context).activeNotifications) {
            if (sbn.id in 10_000 until 20_000) {
                val alarmId = sbn.id - 10_000
                if (alarmId !in valid) nm(context).cancel(sbn.id)
            }
        }
    }

    // ---------------------------------------------------- Verpasster Wecker

    fun showMissed(context: Context, item: Item) {
        ensureChannels(context)
        val title = if (item.isAlarm) s(context, "missedAlarm", "Missed alarm") else s(context, "timerExpired", "Time's up")
        val n = NotificationCompat.Builder(context, CH_MISSED)
            .setSmallIcon(R.drawable.ic_stat_alarm)
            .setContentTitle(title)
            .setContentText("${item.title} · ${time(context, item.triggerAtUtcMs)}")
            .setContentIntent(openAppIntent(context, if (item.isAlarm) 0 else 2))
            .setAutoCancel(true)
            .build()
        notify(context, missedId(item.key), n)
    }

    // ----------------------------------------------------------- Klingeln

    fun ringing(context: Context, item: Item, fullScreen: PendingIntent, actions: List<Pair<String, PendingIntent>>): Notification {
        ensureChannels(context)
        val text = if (item.isAlarm) time(context, item.triggerAtUtcMs) else s(context, "timerExpired", "Time's up")
        val b = NotificationCompat.Builder(context, CH_ALARM)
            .setSmallIcon(R.drawable.ic_stat_alarm)
            .setContentTitle(item.title)
            .setContentText(text)
            .setCategory(if (item.isAlarm) NotificationCompat.CATEGORY_ALARM else NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setFullScreenIntent(fullScreen, true)
            .setContentIntent(fullScreen)
        actions.forEach { (label, pi) -> b.addAction(0, label, pi) }
        return b.build()
    }

    // -------------------------------------------------- Laufende Timer/Stoppuhr

    fun updateOngoing(context: Context, state: JSONObject) {
        ensureChannels(context)
        val timers = state.optJSONArray("timers")
        val shown = mutableSetOf<Int>()
        if (timers != null) {
            for (i in 0 until timers.length()) {
                val t = timers.getJSONObject(i)
                val id = t.getInt("id")
                shown.add(timerId(id))
                val paused = t.optBoolean("paused")
                val b = NotificationCompat.Builder(context, CH_TIMER_RUNNING)
                    .setSmallIcon(R.drawable.ic_stat_timer)
                    .setContentTitle(t.optString("title"))
                    .setContentIntent(openAppIntent(context, 2))
                    .setOngoing(!paused)
                    .setOnlyAlertOnce(true)
                    .setSilent(true)
                    .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
                if (paused) {
                    val remaining = t.optLong("remainingMs") / 1000
                    b.setContentText(String.format("%d:%02d:%02d", remaining / 3600, remaining / 60 % 60, remaining % 60))
                    b.addAction(0, s(context, "resume", "Resume"), eventIntent(context, "timerResume", id))
                    b.addAction(0, s(context, "reset", "Reset"), eventIntent(context, "timerReset", id))
                } else {
                    b.setUsesChronometer(true).setChronometerCountDown(true).setWhen(t.optLong("endsAtUtcMs")).setShowWhen(true)
                    b.addAction(0, s(context, "pause", "Pause"), eventIntent(context, "timerPause", id))
                    b.addAction(0, s(context, "addMinute", "+1:00"), eventIntent(context, "timerAddMinute", id))
                }
                notify(context, timerId(id), b.build())
            }
        }
        val sw = state.optJSONObject("stopwatch")
        if (sw != null) {
            shown.add(ID_STOPWATCH)
            val running = sw.optBoolean("running")
            val b = NotificationCompat.Builder(context, CH_STOPWATCH)
                .setSmallIcon(R.drawable.ic_stat_timer)
                .setContentTitle(sw.optString("title"))
                .setContentIntent(openAppIntent(context, 3))
                .setOngoing(running)
                .setSilent(true)
                .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
            val elapsed = sw.optLong("elapsedMs")
            if (running) {
                b.setUsesChronometer(true).setWhen(sw.optLong("startedAtUtcMs") - elapsed).setShowWhen(true)
                b.addAction(0, s(context, "pause", "Pause"), eventIntent(context, "stopwatchPause", 0))
                b.addAction(0, s(context, "lap", "Lap"), eventIntent(context, "stopwatchLap", 0))
            } else {
                val sec = elapsed / 1000
                b.setContentText(String.format("%d:%02d:%02d", sec / 3600, sec / 60 % 60, sec % 60))
                b.addAction(0, s(context, "resume", "Resume"), eventIntent(context, "stopwatchResume", 0))
                b.addAction(0, s(context, "reset", "Reset"), eventIntent(context, "stopwatchReset", 0))
            }
            notify(context, ID_STOPWATCH, b.build())
        }
        for (sbn in nm(context).activeNotifications) {
            val isOngoing = sbn.id == ID_STOPWATCH || sbn.id in 2000 until 3000
            if (isOngoing && sbn.id !in shown) nm(context).cancel(sbn.id)
        }
    }
}
