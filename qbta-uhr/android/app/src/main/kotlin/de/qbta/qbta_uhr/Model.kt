package de.qbta.qbta_uhr

import org.json.JSONArray
import org.json.JSONObject

/**
 * Ein geplanter Zeitpunkt, wie ihn Flutter übergibt (Gegenstück:
 * `ScheduleItem` in lib/core/platform/platform_bridge.dart).
 */
class Item(val json: JSONObject) {
    val kind: String get() = json.optString("kind", "alarm")
    val id: Int get() = json.optInt("id")
    val triggerAtUtcMs: Long get() = json.optLong("triggerAtUtcMs")
    val title: String get() = json.optString("title")
    val soundId: String get() = json.optString("soundId", "silent")
    val vibrate: Boolean get() = json.optBoolean("vibrate")
    val gradualVolumeSeconds: Int get() = json.optInt("gradualVolumeSeconds")
    val silenceAfterMinutes: Int get() = json.optInt("silenceAfterMinutes", 10)
    val snoozeMinutes: Int get() = json.optInt("snoozeMinutes", 10)
    val volume: Double get() = json.optDouble("volume", 1.0)
    val isUpcomingNotice: Boolean get() = json.optBoolean("isUpcomingNotice")
    val alarmTimeUtcMs: Long get() = json.optLong("alarmTimeUtcMs", 0)
    val volumeButtons: String get() = json.optString("volumeButtons", "volume")

    val isAlarm: Boolean get() = kind == "alarm"
    val key: String get() = "$kind:$id"

    fun withTrigger(ms: Long): Item = Item(JSONObject(json.toString()).put("triggerAtUtcMs", ms))

    companion object {
        fun fromMap(map: Map<*, *>): Item = Item(JSONObject(map))
    }
}

/** Ereignis für Flutter (Gegenstück: `PlatformEvent`). */
object Events {
    fun create(type: String, id: Int, atUtcMs: Long = System.currentTimeMillis(), untilUtcMs: Long? = null): JSONObject =
        JSONObject().apply {
            put("type", type)
            put("id", id)
            put("atUtcMs", atUtcMs)
            if (untilUtcMs != null) put("untilUtcMs", untilUtcMs)
        }
}

/** JSON → Kotlin-Strukturen für den MethodChannel. */
object Json {
    fun toMap(o: JSONObject): Map<String, Any?> = o.keys().asSequence().associateWith { k -> unwrap(o.get(k)) }

    fun toList(a: JSONArray): List<Any?> = (0 until a.length()).map { unwrap(a.get(it)) }

    private fun unwrap(v: Any?): Any? = when (v) {
        JSONObject.NULL -> null
        is JSONObject -> toMap(v)
        is JSONArray -> toList(v)
        else -> v
    }
}
