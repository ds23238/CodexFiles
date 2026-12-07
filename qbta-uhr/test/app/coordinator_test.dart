import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/app/coordinator.dart';
import 'package:qbta_uhr/core/db/database.dart';
import 'package:qbta_uhr/core/platform/platform_bridge.dart';
import 'package:qbta_uhr/core/time/clock.dart';
import 'package:qbta_uhr/features/alarm/domain/alarm.dart';
import 'package:qbta_uhr/features/stopwatch/domain/stopwatch_state.dart';
import 'package:qbta_uhr/features/timer/domain/countdown_timer.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late NoopBridge bridge;
  late FakeClock clock;
  late Coordinator c;
  final berlin = zone('Europe/Berlin');
  final now = utc(2026, 10, 5, 8); // Mo 10:00 MESZ

  setUp(() {
    db = AppDatabase.memory();
    bridge = NoopBridge();
    clock = FakeClock(now);
    c = Coordinator(
      db: db,
      bridge: bridge,
      wallClock: clock,
      sessionClock: clock,
      location: () => berlin,
      strings: const CoordinatorStrings(alarm: 'Wecker', timer: 'Timer', stopwatch: 'Stoppuhr'),
    );
  });

  tearDown(() async {
    await c.dispose();
    await db.close();
  });

  test('Planung: Wecker, Hinweis und laufender Timer', () async {
    await c.saveAlarm(const Alarm(id: 0, hour: 7, minute: 0, weekdays: Weekdays.all, label: 'Arbeit'));
    await c.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 5)).start(now));
    final items = bridge.applied.last;
    final alarms = items.where((i) => i.key.kind == RingKind.alarm && !i.isUpcomingNotice).toList();
    expect(alarms, hasLength(8));
    expect(alarms.first.triggerAtUtc, utc(2026, 10, 6, 5));
    expect(alarms.first.title, 'Arbeit');
    final notice = items.singleWhere((i) => i.isUpcomingNotice);
    expect(notice.triggerAtUtc, utc(2026, 10, 6, 3));
    expect(notice.alarmTimeUtc, utc(2026, 10, 6, 5));
    final timer = items.singleWhere((i) => i.key.kind == RingKind.timer);
    expect(timer.triggerAtUtc, now.add(const Duration(minutes: 5)));
    expect(timer.title, 'Timer');
  });

  test('Einmal-Wecker wird nach dem Klingeln deaktiviert', () async {
    final id = await c.saveAlarm(const Alarm(id: 0, hour: 7, minute: 0));
    await c.handle(PlatformEvent(PlatformEventType.alarmFired, id: id, atUtc: utc(2026, 10, 6, 5)));
    expect((await db.alarmById(id))!.enabled, isFalse);
  });

  test('Schlummern und erneutes Klingeln', () async {
    final id = await c.saveAlarm(const Alarm(id: 0, hour: 7, minute: 0));
    final fired = utc(2026, 10, 6, 5);
    await c.handle(PlatformEvent(PlatformEventType.alarmFired, id: id, atUtc: fired));
    final until = fired.add(const Duration(minutes: 10));
    await c.handle(PlatformEvent(PlatformEventType.alarmSnoozed, id: id, atUtc: fired, untilUtc: until));
    expect((await db.alarmById(id))!.snoozedUntil, until);
    clock.now = fired;
    await c.reconcile();
    expect(bridge.applied.last.first.triggerAtUtc, until);
    // Schlummer-Klingeln: Schlummern endet, Wecker bleibt aus.
    await c.handle(PlatformEvent(PlatformEventType.alarmFired, id: id, atUtc: until));
    final a = (await db.alarmById(id))!;
    expect(a.snoozedUntil, isNull);
    expect(a.enabled, isFalse);
  });

  test('„Jetzt beenden“ überspringt nur das nächste Auftreten', () async {
    final id = await c.saveAlarm(const Alarm(id: 0, hour: 7, minute: 0, weekdays: Weekdays.all));
    final next = utc(2026, 10, 6, 5);
    await c.handle(PlatformEvent(PlatformEventType.alarmSkipped, id: id, atUtc: now, untilUtc: next));
    final first = bridge.applied.last.firstWhere((i) => !i.isUpcomingNotice);
    expect(first.triggerAtUtc, utc(2026, 10, 7, 5));
  });

  test('Timer ohne Label erhält überall das automatische Label', () {
    final strings = CoordinatorStrings(
      alarm: 'Wecker',
      timer: 'Timer',
      stopwatch: 'Stoppuhr',
      timerAuto: (d) => '${d.inSeconds}s-Timer',
    );
    expect(strings.timerTitle('', const Duration(seconds: 3)), '3s-Timer');
    expect(strings.timerTitle('Tee', const Duration(seconds: 3)), 'Tee');
    expect(c.strings.timerTitle('', const Duration(seconds: 3)), 'Timer');
  });

  test('Timer-Ereignisse', () async {
    final id = await c.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 1)).start(now));
    await c.handle(PlatformEvent(PlatformEventType.timerFired, id: id, atUtc: now));
    expect((await db.timerById(id))!.status, TimerStatus.ringing);
    await c.handle(PlatformEvent(PlatformEventType.timerAddMinute, id: id, atUtc: now));
    expect((await db.timerById(id))!.status, TimerStatus.running);
    await c.handle(PlatformEvent(PlatformEventType.timerDismissed, id: id, atUtc: now));
    expect((await db.timerById(id))!.status, TimerStatus.idle);
  });

  test('Desktop: klingelnder Timer ohne aktives Klingeln wird erneut übergeben', () async {
    final desktop = Coordinator(
      db: db,
      bridge: bridge,
      wallClock: clock,
      sessionClock: clock,
      location: () => berlin,
      strings: c.strings,
      rescheduleRingingTimers: true,
    );
    final t = const CountdownTimer(id: 0, duration: Duration(minutes: 1)).start(now).ring();
    await db.saveTimer(t);
    expect((await desktop.buildSchedule()).where((i) => i.key.kind == RingKind.timer), hasLength(1));
    // Android (Standard): nicht erneut übergeben – der Dienst klingelt nativ.
    expect((await c.buildSchedule()).where((i) => i.key.kind == RingKind.timer), isEmpty);
  });

  test('Stoppuhr-Aktionen aus Benachrichtigungen', () async {
    final changes = <StopwatchState>[];
    c.stopwatchChanges.listen(changes.add);
    await c.handle(PlatformEvent(PlatformEventType.stopwatchResume, atUtc: now));
    clock.advance(const Duration(seconds: 3));
    await c.handle(PlatformEvent(PlatformEventType.stopwatchLap, atUtc: now));
    final sw = await db.loadStopwatch();
    expect(sw.status, StopwatchStatus.running);
    expect(sw.laps.single.lapTime, const Duration(seconds: 3));
    expect(changes, hasLength(2));
  });

  test('ausstehende Ereignisse werden beim Start verarbeitet', () async {
    final id = await c.saveAlarm(const Alarm(id: 0, hour: 7, minute: 0));
    final pendingBridge = _PendingBridge([PlatformEvent(PlatformEventType.alarmFired, id: id, atUtc: now)]);
    final c2 = Coordinator(
      db: db,
      bridge: pendingBridge,
      wallClock: clock,
      sessionClock: clock,
      location: () => berlin,
      strings: c.strings,
    );
    await c2.start();
    expect((await db.alarmById(id))!.enabled, isFalse);
    await c2.dispose();
  });
}

class _PendingBridge extends NoopBridge {
  _PendingBridge(this.pending);

  final List<PlatformEvent> pending;

  @override
  Future<List<PlatformEvent>> takePendingEvents() async => pending;
}
