package de.qbta.qbta_uhr

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock

/**
 * Plant die nächsten Zeitpunkte beim AlarmManager.
 *
 * Es gibt genau drei PendingIntents: nächster Wecker (`setAlarmClock`,
 * Doze-sicher, Wecker-Symbol in der Statusleiste), nächster Timer
 * (`setExactAndAllowWhileIdle` auf Basis von `elapsedRealtime`, immun gegen
 * Uhrumstellungen) und nächster Hinweis. Nach jedem Auslösen wird aus der
 * gespeicherten Liste neu geplant – auch ohne Flutter.
 */
object Scheduler {
    const val ACTION_FIRE_ALARM = "de.qbta.uhr.FIRE_ALARM"
    const val ACTION_FIRE_TIMER = "de.qbta.uhr.FIRE_TIMER"
    const val ACTION_NOTICE = "de.qbta.uhr.NOTICE"

    private const val REQ_ALARM = 1
    private const val REQ_TIMER = 2
    private const val REQ_NOTICE = 3

    /** Ersetzt alle Zeitpunkte (von Flutter aufgerufen). */
    fun apply(context: Context, items: List<Item>) {
        Store.setItems(context, items)
        Notifications.cancelStaleNotices(context, items)
        reschedule(context)
    }

    /** Plant aus der gespeicherten Liste neu (nach Auslösen, Neustart …). */
    fun reschedule(context: Context) {
        val items = Store.items(context)
        val am = context.getSystemService(AlarmManager::class.java)

        val nextAlarm = items.filter { it.isAlarm && !it.isUpcomingNotice }.minByOrNull { it.triggerAtUtcMs }
        val alarmPi = pending(context, ACTION_FIRE_ALARM, REQ_ALARM)
        if (nextAlarm == null) {
            am.cancel(alarmPi)
        } else {
            val show = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java).putExtra("tab", 0),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            try {
                am.setAlarmClock(AlarmManager.AlarmClockInfo(nextAlarm.triggerAtUtcMs, show), alarmPi)
            } catch (e: SecurityException) {
                // Ohne Berechtigung für exakte Wecker: bestmöglicher Ersatz.
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextAlarm.triggerAtUtcMs, alarmPi)
            }
        }

        val nextTimer = items.filter { !it.isAlarm }.minByOrNull { it.triggerAtUtcMs }
        val timerPi = pending(context, ACTION_FIRE_TIMER, REQ_TIMER)
        if (nextTimer == null) {
            am.cancel(timerPi)
        } else {
            val elapsed = SystemClock.elapsedRealtime() + (nextTimer.triggerAtUtcMs - System.currentTimeMillis())
            exact(am, AlarmManager.ELAPSED_REALTIME_WAKEUP, elapsed, timerPi)
        }

        val now = System.currentTimeMillis()
        val notices = items.filter { it.isUpcomingNotice && it.alarmTimeUtcMs > now }
        notices.filter { it.triggerAtUtcMs <= now }.forEach { Notifications.showUpcoming(context, it) }
        val nextNotice = notices.filter { it.triggerAtUtcMs > now }.minByOrNull { it.triggerAtUtcMs }
        val noticePi = pending(context, ACTION_NOTICE, REQ_NOTICE)
        if (nextNotice == null) {
            am.cancel(noticePi)
        } else {
            exact(am, AlarmManager.RTC_WAKEUP, nextNotice.triggerAtUtcMs, noticePi)
        }
    }

    private fun exact(am: AlarmManager, type: Int, at: Long, pi: PendingIntent) {
        val canExact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()
        try {
            if (canExact) am.setExactAndAllowWhileIdle(type, at, pi) else am.setAndAllowWhileIdle(type, at, pi)
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(type, at, pi)
        }
    }

    private fun pending(context: Context, action: String, req: Int): PendingIntent =
        PendingIntent.getBroadcast(
            context, req,
            Intent(context, AlarmReceiver::class.java).setAction(action),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    /** Entfernt fällige Elemente einer Art aus der Liste und liefert sie. */
    fun takeDue(context: Context, alarms: Boolean): List<Item> {
        val now = System.currentTimeMillis() + 1000
        val due = mutableListOf<Item>()
        Store.update(context) { list ->
            val it = list.iterator()
            while (it.hasNext()) {
                val item = it.next()
                if (!item.isUpcomingNotice && item.isAlarm == alarms && item.triggerAtUtcMs <= now) {
                    due.add(item)
                    it.remove()
                }
            }
        }
        return due
    }

    /** Fügt einen Zeitpunkt hinzu (Schlummern, +1:00) und plant neu. */
    fun add(context: Context, item: Item) {
        Store.update(context) { list ->
            list.removeAll { it.key == item.key && !it.isUpcomingNotice && it.triggerAtUtcMs == item.triggerAtUtcMs }
            list.add(item)
        }
        reschedule(context)
    }

    /** Entfernt das Auftreten eines Weckers zu [atUtcMs] (Jetzt beenden). */
    fun removeOccurrence(context: Context, key: String, atUtcMs: Long) {
        Store.update(context) { list ->
            list.removeAll { it.key == key && (it.triggerAtUtcMs == atUtcMs || (it.isUpcomingNotice && it.alarmTimeUtcMs == atUtcMs)) }
        }
        reschedule(context)
    }
}
