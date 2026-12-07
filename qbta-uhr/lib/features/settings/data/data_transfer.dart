import 'dart:convert';

import '../../../core/db/database.dart';
import '../../alarm/domain/alarm.dart';
import '../domain/app_settings.dart';
import '../domain/sounds.dart';

/// Export und Import aller Nutzerdaten als JSON (docs/PLAN.md, Abschnitt 7).
///
/// Laufzeitzustände (laufende Timer, Stoppuhr) werden nicht exportiert.
/// Eigene Tondateien werden nicht mitexportiert, sondern beim Import auf den
/// Standardton zurückgesetzt.
abstract final class DataTransfer {
  static const String format = 'qbta-uhr-export';
  static const int version = 1;

  static Future<String> export(AppDatabase db, {DateTime? now}) async {
    final alarms = await db.allAlarms();
    final clocks = await db.allWorldClocks();
    final presets = await db.select(db.timerPresets).get();
    final settings = await db.loadSettings();
    final data = {
      'format': format,
      'version': version,
      'exportedAt': (now ?? DateTime.now().toUtc()).toIso8601String(),
      'alarms': [
        for (final a in alarms)
          {
            'hour': a.hour,
            'minute': a.minute,
            'weekdays': a.weekdays,
            'oneShotDate': a.oneShotDate?.toIso8601String(),
            'enabled': a.enabled,
            'label': a.label,
            'soundId': a.soundId,
            'vibrate': a.vibrate,
            'gradualVolumeSeconds': a.gradualVolumeSeconds,
            'snoozeMinutes': a.snoozeMinutes,
          },
      ],
      'worldClocks': [
        for (final c in clocks) {'timeZone': c.timeZone, 'cityId': c.cityId, 'name': c.cityName},
      ],
      'timerPresets': [
        for (final p in presets) {'label': p.label, 'durationMs': p.durationMs},
      ],
      'settings': settings.toMap(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Importiert [json]. Bei [replace] werden vorhandene Daten vorher gelöscht.
  ///
  /// Wirft [FormatException] bei ungültigen Daten; dann bleibt alles
  /// unverändert (Transaktion).
  static Future<void> import(AppDatabase db, String json, {required bool replace}) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      rethrow;
    }
    if (decoded is! Map<String, Object?> || decoded['format'] != format) {
      throw const FormatException('Keine QBTA-Uhr-Exportdatei');
    }
    final v = decoded['version'];
    if (v is! int || v > version) throw const FormatException('Nicht unterstützte Version');

    List<Map<String, Object?>> list(String key) {
      final l = decoded as Map<String, Object?>;
      final value = l[key];
      if (value == null) return const [];
      if (value is! List<Object?>) throw FormatException('$key ist keine Liste');
      return [
        for (final e in value)
          if (e is Map<String, Object?>) e else throw FormatException('$key enthält ungültige Einträge'),
      ];
    }

    final alarms = <Alarm>[];
    for (final m in list('alarms')) {
      final hour = m['hour'];
      final minute = m['minute'];
      if (hour is! int || minute is! int || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        throw const FormatException('Ungültige Weckzeit');
      }
      final sound = m['soundId'] is String ? m['soundId']! as String : Alarm.defaultSoundId;
      final label = m['label'] is String ? m['label']! as String : '';
      alarms.add(
        Alarm(
          id: 0,
          hour: hour,
          minute: minute,
          weekdays: (m['weekdays'] is int ? m['weekdays']! as int : 0) & 0x7F,
          oneShotDate: m['oneShotDate'] is String ? DateTime.tryParse(m['oneShotDate']! as String)?.toUtc() : null,
          enabled: m['enabled'] is bool ? m['enabled']! as bool : true,
          label: label.length > Alarm.maxLabelLength ? label.substring(0, Alarm.maxLabelLength) : label,
          soundId: Sounds.filePath(sound) != null ? Alarm.defaultSoundId : sound,
          vibrate: m['vibrate'] is bool ? m['vibrate']! as bool : true,
          gradualVolumeSeconds: m['gradualVolumeSeconds'] is int ? m['gradualVolumeSeconds']! as int : 0,
          snoozeMinutes: m['snoozeMinutes'] is int ? m['snoozeMinutes']! as int : null,
        ),
      );
    }
    final clocks = list('worldClocks');
    final presets = list('timerPresets');
    final settingsMap = decoded['settings'];

    await db.transaction(() async {
      if (replace) {
        await db.delete(db.alarms).go();
        await db.delete(db.worldClocks).go();
        await db.delete(db.timerPresets).go();
      }
      for (final a in alarms) {
        await db.saveAlarm(a);
      }
      for (final c in clocks) {
        if (c['timeZone'] is String && c['name'] is String) {
          await db.addWorldClock(
            tzId: c['timeZone']! as String,
            cityId: c['cityId'] is int ? c['cityId']! as int : 0,
            name: c['name']! as String,
          );
        }
      }
      for (final p in presets) {
        if (p['durationMs'] is int) {
          await db.addTimerPreset(
            p['label'] is String ? p['label']! as String : '',
            Duration(milliseconds: p['durationMs']! as int),
          );
        }
      }
      if (settingsMap is Map<String, Object?>) {
        final s = AppSettings.fromMap(settingsMap);
        await db.saveSettings(
          Sounds.filePath(s.timerSoundId) != null ? s.withValue('timerSoundId', const AppSettings().timerSoundId) : s,
        );
      }
    });
  }
}
