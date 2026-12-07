import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/time/local_time_resolver.dart';

import '../../helpers.dart';

void main() {
  group('resolveLocalTime', () {
    test('normale Zeit in Berlin (Winter, UTC+1)', () {
      expect(resolveLocalTime(zone('Europe/Berlin'), 2026, 1, 15, 7, 0), utc(2026, 1, 15, 6));
    });

    test('normale Zeit in Berlin (Sommer, UTC+2)', () {
      expect(resolveLocalTime(zone('Europe/Berlin'), 2026, 7, 1, 7, 0), utc(2026, 7, 1, 5));
    });

    test('nicht existierende Zeit (Frühjahr) → Umstellungszeitpunkt 03:00', () {
      // 29.03.2026: 02:00 → 03:00 MESZ; 02:30 existiert nicht.
      final t = resolveLocalTime(zone('Europe/Berlin'), 2026, 3, 29, 2, 30);
      expect(t, utc(2026, 3, 29, 1));
    });

    test('doppelte Zeit (Herbst) → erstes Auftreten', () {
      // 25.10.2026: 03:00 MESZ → 02:00 MEZ; 02:30 gibt es zweimal.
      final t = resolveLocalTime(zone('Europe/Berlin'), 2026, 10, 25, 2, 30);
      expect(t, utc(2026, 10, 25, 0, 30));
    });

    test('New York Frühjahr: 02:15 → 03:00 EDT', () {
      // 08.03.2026: 02:00 EST → 03:00 EDT (07:00 UTC).
      expect(resolveLocalTime(zone('America/New_York'), 2026, 3, 8, 2, 15), utc(2026, 3, 8, 7));
    });

    test('Lord Howe: 30-Minuten-Umstellung', () {
      // 04.10.2026: 02:00 → 02:30 (UTC+10:30 → UTC+11); 02:15 existiert nicht.
      final t = resolveLocalTime(zone('Australia/Lord_Howe'), 2026, 10, 4, 2, 15);
      expect(t, utc(2026, 10, 3, 15, 30));
    });

    test('Pacific/Apia 2011: übersprungener Tag', () {
      // Der 30.12.2011 fiel in Samoa vollständig aus.
      final t = resolveLocalTime(zone('Pacific/Apia'), 2011, 12, 30, 7, 0);
      // Erster gültiger Zeitpunkt danach: 31.12.2011 00:00 (UTC+14) = 30.12. 10:00 UTC.
      expect(t, utc(2011, 12, 30, 10));
    });

    test('UTC', () {
      expect(resolveLocalTime(zone('UTC'), 2026, 2, 28, 23, 59), utc(2026, 2, 28, 23, 59));
    });
  });

  test('localDateOf', () {
    // 23:30 UTC ist in Berlin bereits der nächste Tag.
    expect(localDateOf(zone('Europe/Berlin'), utc(2026, 1, 1, 23, 30)), utc(2026, 1, 2));
  });
}
