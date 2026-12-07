import 'package:timezone/timezone.dart' as tz;

import '../../../core/time/local_time_resolver.dart';
import 'alarm.dart';

/// Berechnet Auslösezeitpunkte von Weckern.
///
/// Wecker sind an die lokale Wanduhr gebunden: Ein 7:00-Wecker klingelt nach
/// einem Zeitzonenwechsel um 7:00 in der neuen Zone. Die Datenbank speichert
/// deshalb nur Uhrzeit und Wiederholung; Zeitpunkte werden hier stets neu
/// berechnet.
abstract final class NextOccurrence {
  /// Maximale Suchweite. Eine Woche plus Puffer reicht für jede Wiederholung,
  /// zusätzlich wird ein übersprungenes Auftreten abgedeckt.
  static const int _searchDays = 15;

  /// Nächster Auslösezeitpunkt (UTC) strikt nach [afterUtc] oder `null`.
  static DateTime? after(Alarm alarm, DateTime afterUtc, tz.Location location) {
    // Geschlummerte Wecker klingeln auch dann erneut, wenn ein einmaliger
    // Wecker nach dem ersten Klingeln bereits deaktiviert wurde. Beim
    // manuellen Ausschalten wird `snoozedUntil` gelöscht.
    final snoozed = alarm.snoozedUntil;
    if (snoozed != null && snoozed.isAfter(afterUtc)) return snoozed;

    if (!alarm.enabled) return null;

    final oneShotDate = alarm.oneShotDate;
    if (oneShotDate != null) {
      final t = _resolve(alarm, location, oneShotDate);
      return t.isAfter(afterUtc) && !_skipped(alarm, t) ? t : null;
    }

    final today = localDateOf(location, afterUtc);
    for (var i = 0; i < _searchDays; i++) {
      final day = today.add(Duration(days: i));
      if (alarm.isRepeating && !Weekdays.contains(alarm.weekdays, day.weekday)) {
        continue;
      }
      final t = _resolve(alarm, location, day);
      if (!t.isAfter(afterUtc) || _skipped(alarm, t)) continue;
      return t;
    }
    return null;
  }

  /// Alle Auslösezeitpunkte innerhalb von [horizon] ab [nowUtc].
  ///
  /// Wird an Android übergeben, damit auch ohne laufende Flutter-Engine die
  /// folgenden Wecker geplant werden können.
  static List<DateTime> upcoming(
    Alarm alarm,
    DateTime nowUtc,
    tz.Location location, {
    Duration horizon = const Duration(days: 8),
    int max = 16,
  }) {
    final end = nowUtc.add(horizon);
    final result = <DateTime>[];
    var cursor = nowUtc;
    while (result.length < max) {
      final next = after(alarm, cursor, location);
      if (next == null || next.isAfter(end)) break;
      result.add(next);
      // Einmalige Wecker klingeln genau einmal (ggf. nach dem Schlummern).
      final isSnooze = next == alarm.snoozedUntil;
      if (!alarm.isRepeating && !isSnooze) break;
      cursor = next;
    }
    return result;
  }

  static DateTime _resolve(Alarm alarm, tz.Location location, DateTime day) =>
      resolveLocalTime(location, day.year, day.month, day.day, alarm.hour, alarm.minute);

  static bool _skipped(Alarm alarm, DateTime t) {
    final skip = alarm.skipUntil;
    return skip != null && !t.isAfter(skip);
  }
}
