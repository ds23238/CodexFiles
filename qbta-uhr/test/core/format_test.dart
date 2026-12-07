import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/util/format.dart';

void main() {
  test('formatCountdown', () {
    expect(formatCountdown(const Duration(minutes: 5, seconds: 9)), '5:09');
    expect(formatCountdown(const Duration(hours: 1, minutes: 5, seconds: 9)), '1:05:09');
    expect(formatCountdown(const Duration(milliseconds: 100)), '0:01');
    expect(formatCountdown(Duration.zero), '0:00');
    expect(formatCountdown(const Duration(seconds: -12)), '−0:12');
  });

  test('formatStopwatch', () {
    expect(formatStopwatch(const Duration(minutes: 5, seconds: 9, milliseconds: 420)), '05:09.42');
    expect(formatStopwatch(const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 40)), '1:02:03.04');
  });

  test('orderedWeekdays', () {
    expect(orderedWeekdays(DateTime.monday), [1, 2, 3, 4, 5, 6, 7]);
    expect(orderedWeekdays(DateTime.sunday), [7, 1, 2, 3, 4, 5, 6]);
  });
}
