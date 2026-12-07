package de.qbta.qbta_uhr

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * Kleine native Ablage im geräteverschlüsselten Speicher (Direct Boot):
 * * geplante Zeitpunkte (Kopie dessen, was Flutter zuletzt übergeben hat),
 * * Warteschlange von Ereignissen für Flutter,
 * * lokalisierte Texte für Benachrichtigungen,
 * * bereits angezeigte Hinweise.
 *
 * So kann ein Wecker auch nach einem Neustart vor dem ersten Entsperren
 * klingeln und Aktionen werden nie verloren, wenn Flutter nicht läuft.
 * Alles liegt in `noBackupFilesDir` (kein Cloud-Backup).
 */
object Store {
    private val lock = Any()

    private fun dir(context: Context): File {
        val ctx = context.createDeviceProtectedStorageContext()
        return ctx.noBackupFilesDir.also { it.mkdirs() }
    }

    private fun read(context: Context, name: String): String? {
        val f = File(dir(context), name)
        return if (f.exists()) f.readText() else null
    }

    private fun write(context: Context, name: String, text: String) {
        val f = File(dir(context), name)
        val tmp = File(dir(context), "$name.tmp")
        tmp.writeText(text)
        tmp.renameTo(f)
    }

    // ------------------------------------------------------------- Planung

    fun items(context: Context): List<Item> = synchronized(lock) {
        val arr = read(context, "schedule.json")?.let { runCatching { JSONArray(it) }.getOrNull() } ?: JSONArray()
        (0 until arr.length()).map { Item(arr.getJSONObject(it)) }
    }

    fun setItems(context: Context, items: List<Item>) = synchronized(lock) {
        val arr = JSONArray()
        items.sortedBy { it.triggerAtUtcMs }.forEach { arr.put(it.json) }
        write(context, "schedule.json", arr.toString())
    }

    fun update(context: Context, change: (MutableList<Item>) -> Unit) = synchronized(lock) {
        val list = items(context).toMutableList()
        change(list)
        setItems(context, list)
    }

    // ---------------------------------------------------------- Ereignisse

    fun enqueue(context: Context, event: JSONObject) = synchronized(lock) {
        val arr = read(context, "events.json")?.let { runCatching { JSONArray(it) }.getOrNull() } ?: JSONArray()
        arr.put(event)
        write(context, "events.json", arr.toString())
    }

    fun takeEvents(context: Context): List<Map<String, Any?>> = synchronized(lock) {
        val arr = read(context, "events.json")?.let { runCatching { JSONArray(it) }.getOrNull() } ?: JSONArray()
        write(context, "events.json", "[]")
        (0 until arr.length()).map { Json.toMap(arr.getJSONObject(it)) }
    }

    // --------------------------------------------------------------- Texte

    fun setStrings(context: Context, strings: Map<*, *>) = synchronized(lock) {
        write(context, "strings.json", JSONObject(strings).toString())
    }

    fun string(context: Context, key: String, fallback: String): String = synchronized(lock) {
        val o = read(context, "strings.json")?.let { runCatching { JSONObject(it) }.getOrNull() }
        o?.optString(key)?.takeIf { it.isNotEmpty() } ?: fallback
    }

    // --------------------------------------------------- Angezeigte Hinweise

    fun noticeShown(context: Context, key: String): Boolean = synchronized(lock) {
        (read(context, "notices.json") ?: "").lines().contains(key)
    }

    fun markNotice(context: Context, key: String) = synchronized(lock) {
        val lines = (read(context, "notices.json") ?: "").lines().filter { it.isNotBlank() }.takeLast(50)
        write(context, "notices.json", (lines + key).joinToString("\n"))
    }
}
