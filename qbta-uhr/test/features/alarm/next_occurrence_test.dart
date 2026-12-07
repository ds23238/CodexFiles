import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/features/alarm/domain/alarm.dart';
import 'package:qbta_uhr/features/alarm/domain/next_occurrence.dart';

import '../../helpers.dart';

void main() {
  final berlin = zone('Europe/Berlin');
  // Montag, 5. Oktober 2026, 10:00 MESZ
  final now = utc(2026, 10, 5, 8);

  Alarm alarm({int h = 7, int m = 0, int days = Weekdays.none, bool enabled = true}) =>
      Alarm(id: 1, hour: h, minute: m, weekdays: days, enabled: enabled);

  test('einmalig: Zeit heute vergangen → morgen', () {
    expect(NextOccurrence.after(alarm(), now, berlin), utc(2026, 10, 6, 5));
  });

  test('einmalig: Zeit heute noch offen → heute', () {
    expect(NextOccurrence.after(alarm(h: 18, m: 30), now, berlin), utc(2026, 10, 5, 16, 30));
  });

  test('deaktiviert → null', () {
    expect(NextOccurrence.after(alarm(enabled: false), now, berlin), isNull);
  });

  test('Wochentage: nur Samstag', () {
    final a = alarm(days: Weekdays.bit(DateTime.saturday));
    expect(NextOccurrence.after(a, now, berlin), utc(2026, 10, 10, 5));
  });

  test('Werktags am Freitagabend → Montag', () {
    final friday = utc(2026, 10, 9, 20);
    expect(NextOccurrence.after(alarm(days: Weekdays.workdays), friday, berlin), utc(2026, 10, 12, 5));
  });

  test('Sommerzeitende: Uhrzeit bleibt Wanduhrzeit (UTC-Offset wechselt)', () {
    final a = alarm(days: Weekdays.all);
    // Sa 24.10. 07:00 MESZ = 05:00 UTC, So 25.10. 07:00 MEZ = 06:00 UTC
    expect(NextOccurrence.after(a, utc(2026, 10, 24, 6), berlin), utc(2026, 10, 25, 6));
  });

  test('Wecker 02:30 am Umstellungstag (Frühjahr) klingelt um 03:00', () {
    final a = alarm(h: 2, m: 30);
    expect(NextOccurrence.after(a, utc(2026, 3, 28, 12), berlin), utc(2026, 3, 29, 1));
  });

  test('Wecker 02:30 am Umstellungstag (Herbst) klingelt nur einmal', () {
    final a = alarm(h: 2, m: 30, days: Weekdays.all);
    final first = NextOccurrence.after(a, utc(2026, 10, 24, 12), berlin)!;
    expect(first, utc(2026, 10, 25, 0, 30));
    // Nach dem ersten Auftreten folgt der Montag – nicht die zweite 02:30.
    expect(NextOccurrence.after(a, first, berlin), utc(2026, 10, 26, 1, 30));
  });

  test('Zeitzonenwechsel: 7:00 gilt in der neuen Zone', () {
    final tokyo = zone('Asia/Tokyo');
    expect(NextOccurrence.after(alarm(), now, tokyo), utc(2026, 10, 5, 22));
  });

  test('übersprungenes Auftreten', () {
    final a = alarm(days: Weekdays.all).copyWith(skipUntil: () => utc(2026, 10, 6, 5));
    expect(NextOccurrence.after(a, now, berlin), utc(2026, 10, 7, 5));
  });

  test('Schlummern hat Vorrang, auch bei deaktiviertem Einmal-Wecker', () {
    final a = alarm(enabled: false).copyWith(snoozedUntil: () => utc(2026, 10, 5, 8, 10));
    expect(NextOccurrence.after(a, now, berlin), utc(2026, 10, 5, 8, 10));
  });

  test('abgelaufenes Schlummern wird ignoriert', () {
    final a = alarm(days: Weekdays.all).copyWith(snoozedUntil: () => utc(2026, 10, 5, 7));
    expect(NextOccurrence.after(a, now, berlin), utc(2026, 10, 6, 5));
  });

  test('festes Datum', () {
    final a = alarm().copyWith(oneShotDate: () => utc(2026, 12, 24));
    expect(NextOccurrence.after(a, now, berlin), utc(2026, 12, 24, 6));
    expect(NextOccurrence.after(a, utc(2026, 12, 25), berlin), isNull);
  });

  test('upcoming: tägliche Wecker innerhalb des Horizonts', () {
    final list = NextOccurrence.upcoming(alarm(days: Weekdays.all), now, berlin);
    expect(list, hasLength(8));
    expect(list.first, utc(2026, 10, 6, 5));
    for (var i = 1; i < list.length; i++) {
      expect(list[i].isAfter(list[i - 1]), isTrue);
    }
  });

  test('upcoming: einmaliger Wecker genau einmal', () {
    expect(NextOccurrence.upcoming(alarm(), now, berlin), [utc(2026, 10, 6, 5)]);
  });

  test('Weekdays-Hilfen', () {
    expect(Weekdays.toList(Weekdays.weekend), [DateTime.saturday, DateTime.sunday]);
    expect(Weekdays.toggle(Weekdays.none, DateTime.monday), 1);
    expect(Weekdays.contains(Weekdays.workdays, DateTime.friday), isTrue);
    expect(Weekdays.contains(Weekdays.workdays, DateTime.sunday), isFalse);
  });
}
