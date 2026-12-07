import '../platform/platform_compat.dart';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../features/settings/domain/app_settings.dart';
import '../l10n/gen/app_localizations.dart';

/// Ob 24-Stunden-Format verwendet wird.
///
/// „Automatisch“ folgt auf Android der Systemeinstellung. Auf dem Desktop
/// liefert Flutter dafür keinen verlässlichen Wert, dort entscheidet die
/// Sprache (Deutsch → 24 h, Englisch (US) → 12 h).
bool use24h(BuildContext context, ClockFormat format) {
  switch (format) {
    case ClockFormat.h24:
      return true;
    case ClockFormat.h12:
      return false;
    case ClockFormat.auto:
      final system = isAndroidPlatform ? MediaQuery.maybeAlwaysUse24HourFormatOf(context) : null;
      return system ?? !DateFormat.jm(Localizations.localeOf(context).toLanguageTag()).pattern!.contains('a');
  }
}

/// „07:30“ bzw. („7:30“, „AM“).
({String time, String? period}) formatClock(
  BuildContext context,
  int hour,
  int minute,
  ClockFormat format, {
  int? second,
}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final dt = DateTime(2000, 1, 1, hour, minute, second ?? 0);
  final sec = second != null ? ':ss' : '';
  if (use24h(context, format)) {
    return (time: DateFormat('HH:mm$sec', locale).format(dt), period: null);
  }
  return (time: DateFormat('h:mm$sec', locale).format(dt), period: DateFormat('a', locale).format(dt));
}

String formatClockString(BuildContext context, int hour, int minute, ClockFormat format) {
  final f = formatClock(context, hour, minute, format);
  return f.period == null ? f.time : '${f.time} ${f.period}';
}

/// Timer-Anzeige: „5:09“, „1:05:09“, nach Ablauf „−0:12“.
String formatCountdown(Duration d) {
  final negative = d.isNegative;
  // Aufrunden, damit „0:01“ bis zum Ablauf sichtbar bleibt.
  final totalMs = d.inMilliseconds.abs();
  final totalSeconds = negative ? totalMs ~/ 1000 : (totalMs + 999) ~/ 1000;
  final h = totalSeconds ~/ 3600;
  final m = (totalSeconds % 3600) ~/ 60;
  final s = totalSeconds % 60;
  final body = h > 0 ? '$h:${_two(m)}:${_two(s)}' : '$m:${_two(s)}';
  return negative ? '−$body' : body;
}

/// Stoppuhr-Anzeige: „05:09.42“ bzw. „1:05:09.42“.
String formatStopwatch(Duration d) {
  final cs = (d.inMilliseconds ~/ 10) % 100;
  final s = d.inSeconds % 60;
  final m = d.inMinutes % 60;
  final h = d.inHours;
  return h > 0 ? '$h:${_two(m)}:${_two(s)}.${_two(cs)}' : '${_two(m)}:${_two(s)}.${_two(cs)}';
}

/// „7 Std. 12 Min.“ für Hinweise wie „Wecker in …“.
String formatRelative(AppLocalizations l, Duration d) {
  final totalMinutes = (d.inSeconds / 60).ceil();
  final days = totalMinutes ~/ (24 * 60);
  final hours = (totalMinutes % (24 * 60)) ~/ 60;
  final minutes = totalMinutes % 60;
  if (days > 0) return l.durationDaysHours(days, hours);
  if (hours > 0) return l.durationHoursMinutes(hours, minutes);
  return l.durationMinutes(minutes < 1 ? 1 : minutes);
}

/// Wochentagsbuchstaben/-kürzel in Reihenfolge ab [firstWeekday].
List<int> orderedWeekdays(int firstWeekday) => [for (var i = 0; i < 7; i++) ((firstWeekday - 1 + i) % 7) + 1];

/// Erster Wochentag gemäß Einstellung oder Sprache.
int firstWeekdayFor(BuildContext context, int setting) {
  if (setting >= DateTime.monday && setting <= DateTime.sunday) return setting;
  final symbols = DateFormat.E(Localizations.localeOf(context).toLanguageTag()).dateSymbols;
  // intl: 0 = Montag … 6 = Sonntag
  return symbols.FIRSTDAYOFWEEK + 1;
}

String weekdayShort(BuildContext context, int weekday) {
  final symbols = DateFormat.E(Localizations.localeOf(context).toLanguageTag()).dateSymbols;
  // intl: SHORTWEEKDAYS beginnt mit Sonntag
  return symbols.STANDALONESHORTWEEKDAYS[weekday % 7];
}

String weekdayNarrow(BuildContext context, int weekday) {
  final symbols = DateFormat.E(Localizations.localeOf(context).toLanguageTag()).dateSymbols;
  return symbols.STANDALONENARROWWEEKDAYS[weekday % 7];
}

String weekdayLong(BuildContext context, int weekday) {
  final symbols = DateFormat.E(Localizations.localeOf(context).toLanguageTag()).dateSymbols;
  return symbols.STANDALONEWEEKDAYS[weekday % 7];
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Kurzbezeichnung einer Dauer für das automatische Label: „1h“, „5m“,
/// „1h 30m“, „45s“.
String shortDuration(AppLocalizations l, Duration d) {
  final parts = <String>[
    if (d.inHours > 0) '${d.inHours}${l.unitH}',
    if (d.inMinutes % 60 > 0) '${d.inMinutes % 60}${l.unitM}',
    if (d.inSeconds % 60 > 0) '${d.inSeconds % 60}${l.unitS}',
  ];
  return parts.isEmpty ? '0${l.unitS}' : parts.join(' ');
}
