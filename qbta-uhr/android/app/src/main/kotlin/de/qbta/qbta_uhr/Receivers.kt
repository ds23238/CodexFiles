package de.qbta.qbta_uhr

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.UserManager

/** Auslösen geplanter Wecker, Timer und Hinweise. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Scheduler.ACTION_FIRE_ALARM -> fire(context, alarms = true)
            Scheduler.ACTION_FIRE_TIMER -> fire(context, alarms = false)
            Scheduler.ACTION_NOTICE -> Scheduler.reschedule(context)
        }
    }

    private fun fire(context: Context, alarms: Boolean) {
        val due = Scheduler.takeDue(context, alarms)
        Scheduler.reschedule(context)
        if (due.isEmpty()) return
        val now = System.currentTimeMillis()
        val catchUpMs = 30 * 60 * 1000L
        // Pro Element nur das späteste fällige Auftreten.
        val latest = due.groupBy { it.key }.map { (_, v) -> v.maxBy { it.triggerAtUtcMs } }
        var toRing: Item? = null
        for (item in latest) {
            val missed = now - item.triggerAtUtcMs > catchUpMs
            val type = when {
                item.isAlarm && missed -> "alarmMissed"
                item.isAlarm -> "alarmFired"
                missed -> "timerReset"
                else -> "timerFired"
            }
            Store.enqueue(context, Events.create(type, item.id, item.triggerAtUtcMs))
            if (missed) {
                Notifications.showMissed(context, item)
            } else if (toRing == null || item.triggerAtUtcMs > toRing.triggerAtUtcMs) {
                toRing = item
            }
        }
        toRing?.let { RingingService.start(context, it) }
        BackgroundRunner.notifyFlutter(context, goAsync())
    }
}

/** Neustart, App-Update, Zeit- und Zeitzonenänderung. */
class SystemReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Sofort aus der Kopie neu planen – funktioniert auch vor dem ersten
        // Entsperren (Direct Boot). Überfällige Zeitpunkte lösen sofort aus.
        Scheduler.reschedule(context)
        val unlocked = context.getSystemService(UserManager::class.java).isUserUnlocked
        if (!unlocked) return
        // Zeitzone neu ermitteln und alle Wecker in Flutter neu berechnen.
        BackgroundRunner.notifyFlutter(context, goAsync(), systemChanged = true)
    }
}

/** Aktionen aus Benachrichtigungen (Hinweis, Timer, Stoppuhr). */
class ActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(EXTRA_ID, 0)
        when (val action = intent.action) {
            ACTION_SKIP -> {
                val at = intent.getLongExtra(EXTRA_AT, 0)
                Store.enqueue(context, Events.create("alarmSkipped", id, untilUtcMs = at))
                Scheduler.removeOccurrence(context, "alarm:$id", at)
                Notifications.cancel(context, Notifications.upcomingId(id))
            }
            ACTION_EVENT -> {
                val type = intent.getStringExtra(EXTRA_TYPE) ?: return
                Store.enqueue(context, Events.create(type, id))
            }
            else -> return
        }
        BackgroundRunner.notifyFlutter(context, goAsync())
    }

    companion object {
        const val ACTION_SKIP = "de.qbta.uhr.SKIP"
        const val ACTION_EVENT = "de.qbta.uhr.EVENT"
        const val EXTRA_ID = "id"
        const val EXTRA_AT = "at"
        const val EXTRA_TYPE = "type"
    }
}
