import 'package:timezone/timezone.dart' as tz;

/// Wandelt eine lokale Wanduhrzeit in einen eindeutigen UTC-Zeitpunkt um.
///
/// Regeln bei Sommerzeitumstellungen (siehe docs/PLAN.md, Abschnitt 8):
/// * **Nicht existierende Zeit** (Zeitsprung vorwärts, z. B. 02:30 am Tag der
///   Umstellung auf Sommerzeit): Ergebnis ist der erste gültige Zeitpunkt
///   danach, also der Umstellungszeitpunkt selbst (03:00).
/// * **Doppelte Zeit** (Zeitsprung rückwärts): Ergebnis ist das **erste**
///   Auftreten.
DateTime resolveLocalTime(tz.Location location, int year, int month, int day, int hour, int minute) {
  // Die lokale Uhrzeit "so tun, als wäre sie UTC".
  final naive = DateTime.utc(year, month, day, hour, minute).millisecondsSinceEpoch;

  // Alle Offsets, die in einem Fenster von ±2 Tagen gelten können. Größere
  // Sprünge (z. B. Pacific/Apia 2011: 24 h) werden dadurch ebenfalls erfasst.
  const window = 2 * Duration.millisecondsPerDay;
  final offsets = <int>{
    for (final probe in [naive - window, naive - window ~/ 2, naive, naive + window ~/ 2, naive + window])
      location.lookupTimeZone(probe).timeZone.offset.inMilliseconds,
  };

  final valid = <int>[];
  for (final offset in offsets) {
    final candidate = naive - offset;
    if (location.lookupTimeZone(candidate).timeZone.offset.inMilliseconds == offset) {
      valid.add(candidate);
    }
  }

  if (valid.isNotEmpty) {
    valid.sort();
    return DateTime.fromMillisecondsSinceEpoch(valid.first, isUtc: true);
  }

  // Lücke: Offset vor der Umstellung verwenden. Der so berechnete Zeitpunkt
  // liegt bereits nach der Umstellung, deren Beginn ist das Ergebnis.
  final offsetBefore = location.lookupTimeZone(naive - window).timeZone.offset.inMilliseconds;
  final afterTransition = location.lookupTimeZone(naive - offsetBefore);
  return DateTime.fromMillisecondsSinceEpoch(afterTransition.start, isUtc: true);
}

/// Lokales Kalenderdatum (ohne Uhrzeit) eines UTC-Zeitpunkts in [location].
DateTime localDateOf(tz.Location location, DateTime instantUtc) {
  final local = tz.TZDateTime.from(instantUtc, location);
  return DateTime.utc(local.year, local.month, local.day);
}
