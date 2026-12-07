import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/features/timer/domain/countdown_timer.dart';
import 'package:qbta_uhr/features/timer/ui/timer_page.dart' show digitsToDuration;

import '../../helpers.dart';

void main() {
  final t0 = utc(2026, 10, 5, 12);
  const fiveMin = Duration(minutes: 5);
  final idle = const CountdownTimer(id: 1, duration: fiveMin);

  test('Start, Pause, Fortsetzen', () {
    final running = idle.start(t0);
    expect(running.status, TimerStatus.running);
    expect(running.remainingAt(t0.add(const Duration(minutes: 2))), const Duration(minutes: 3));

    final paused = running.pause(t0.add(const Duration(minutes: 2)));
    expect(paused.status, TimerStatus.paused);
    expect(paused.remainingAt(t0.add(const Duration(hours: 1))), const Duration(minutes: 3));

    final resumed = paused.start(t0.add(const Duration(minutes: 10)));
    expect(resumed.endsAtUtc, t0.add(const Duration(minutes: 13)));
  });

  test('Ablauf und negative Restzeit', () {
    final running = idle.start(t0);
    final later = t0.add(const Duration(minutes: 5, seconds: 12));
    expect(running.isExpiredAt(later), isTrue);
    expect(running.remainingAt(later), const Duration(seconds: -12));
    expect(running.progressAt(later), 1);
  });

  test('+1:00 in allen Zuständen', () {
    expect(idle.addMinute(t0).duration, const Duration(minutes: 6));
    final running = idle.start(t0).addMinute(t0);
    expect(running.endsAtUtc, t0.add(const Duration(minutes: 6)));
    final paused = idle.start(t0).pause(t0).addMinute(t0);
    expect(paused.remaining, const Duration(minutes: 6));
    final ringing = idle.start(t0).ring().addMinute(t0.add(fiveMin));
    expect(ringing.status, TimerStatus.running);
    expect(ringing.endsAtUtc, t0.add(const Duration(minutes: 6)));
  });

  test('Zurücksetzen behält Dauer', () {
    final reset = idle.start(t0).ring().reset();
    expect(reset.status, TimerStatus.idle);
    expect(reset.endsAtUtc, isNull);
    expect(reset.remainingAt(t0), fiveMin);
  });

  test('Obergrenze 99:59:59', () {
    final max = const CountdownTimer(id: 1, duration: CountdownTimer.maxDuration).addMinute(t0);
    expect(max.duration, CountdownTimer.maxDuration);
  });

  test('Ziffernblock: Ziffern von rechts', () {
    expect(digitsToDuration('5'), const Duration(seconds: 5));
    expect(digitsToDuration('130'), const Duration(minutes: 1, seconds: 30));
    expect(digitsToDuration('9000'), const Duration(minutes: 90));
    expect(digitsToDuration('15000'), const Duration(hours: 1, minutes: 50));
    expect(digitsToDuration('999999'), CountdownTimer.maxDuration);
  });
}
