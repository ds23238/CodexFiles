import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/time/clock.dart';
import 'package:qbta_uhr/features/stopwatch/domain/stopwatch_state.dart';

import '../../helpers.dart';

void main() {
  final t0 = utc(2026, 10, 5, 12);
  Duration s(int sec) => Duration(seconds: sec);

  test('Start, Runden, Pause, Fortsetzen', () {
    var sw = const StopwatchState().start(t0);
    sw = sw.lap(t0.add(s(10)));
    sw = sw.lap(t0.add(s(25)));
    expect(sw.laps.map((l) => l.lapTime), [s(15), s(10)]);
    expect(sw.laps.first.index, 2);
    sw = sw.pause(t0.add(s(30)));
    expect(sw.elapsedAt(t0.add(s(1000))), s(30));
    sw = sw.start(t0.add(s(100)));
    expect(sw.elapsedAt(t0.add(s(110))), s(40));
    expect(sw.currentLapAt(t0.add(s(110))), s(15));
  });

  test('schnellste und langsamste Runde', () {
    var sw = const StopwatchState().start(t0);
    sw = sw.lap(t0.add(s(10))).lap(t0.add(s(15))).lap(t0.add(s(35)));
    expect(sw.extremes, (fastest: 2, slowest: 3));
  });

  test('Runden nur im Laufzustand', () {
    final sw = const StopwatchState().lap(t0);
    expect(sw.laps, isEmpty);
  });

  test('Zurücksetzen', () {
    final sw = const StopwatchState().start(t0).lap(t0.add(s(1))).reset();
    expect(sw.status, StopwatchStatus.idle);
    expect(sw.laps, isEmpty);
  });

  test('AK-S1: Systemzeitsprung beeinflusst laufende Messung nicht', () {
    final source = FakeClock(t0);
    final session = SessionClock(source);
    final sw = const StopwatchState().start(session.nowUtc());
    source.advance(s(10));
    source.jumpWallClock(const Duration(hours: -3));
    expect(sw.elapsedAt(session.nowUtc()), s(10));
  });

  test('Nach dem Ruhezustand (Monotonuhr stand still) folgt die Sitzungsuhr der Wanduhr', () {
    final source = FakeClock(t0);
    final session = SessionClock(source);
    source.advance(s(10));
    // Standby: Wanduhr läuft 5 Minuten weiter, die Monotonuhr nicht.
    source.jumpWallClock(const Duration(minutes: 5));
    final now = session.nowUtc();
    expect(now, source.nowUtc());
    // Ein jetzt gestarteter 3-Minuten-Timer endet in der Zukunft.
    expect(now.add(const Duration(minutes: 3)).isAfter(source.nowUtc()), isTrue);
    source.advance(s(1));
    expect(session.nowUtc(), source.nowUtc());
  });

  test('Kleine Abweichungen bleiben monoton', () {
    final source = FakeClock(t0);
    final session = SessionClock(source);
    source.jumpWallClock(const Duration(milliseconds: 1500));
    expect(session.nowUtc(), t0);
  });
}
