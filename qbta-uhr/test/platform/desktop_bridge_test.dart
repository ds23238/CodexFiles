import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/platform/desktop/desktop_bridge.dart';
import 'package:qbta_uhr/core/platform/desktop/sound_player.dart';
import 'package:qbta_uhr/core/platform/platform_bridge.dart';
import 'package:qbta_uhr/core/time/clock.dart';

import '../helpers.dart';

class _FakePlayer extends SoundPlayer {
  final played = <String>[];
  int stops = 0;

  @override
  Future<void> play(String soundId, {double volume = 1, Duration gradual = Duration.zero, bool loop = true}) async =>
      played.add(soundId);

  @override
  Future<void> stop() async => stops++;
}

class _ThrowingPlayer extends SoundPlayer {
  @override
  Future<void> play(String soundId, {double volume = 1, Duration gradual = Duration.zero, bool loop = true}) async {}

  @override
  Future<void> stop() async => throw StateError('kein Audiogerät');
}

void main() {
  late FakeClock clock;
  late _FakePlayer player;
  late DesktopBridge bridge;
  late List<PlatformEvent> events;
  var rings = 0;

  final t0 = utc(2026, 10, 5, 6);
  ScheduleItem item(int id, DateTime at, {RingKind kind = RingKind.alarm}) =>
      ScheduleItem(key: RingKey(kind, id), triggerAtUtc: at, title: 'Test', soundId: 'builtin:puls', snoozeMinutes: 9);

  setUp(() {
    clock = FakeClock(t0);
    player = _FakePlayer();
    rings = 0;
    bridge = DesktopBridge(
      clock: clock,
      catchUp: () => const Duration(minutes: 30),
      player: player,
      notificationsEnabled: false,
      onRing: () async => rings++,
    );
    events = [];
    bridge.events.listen(events.add);
  });

  tearDown(() => bridge.dispose());

  test('fälliger Wecker klingelt und meldet alarmFired', () async {
    await bridge.applySchedule([item(1, t0.add(const Duration(minutes: 1)))]);
    expect(bridge.ringing.value, isEmpty);
    clock.advance(const Duration(minutes: 1));
    bridge.check();
    await pumpEventQueue();
    expect(bridge.ringing.value.single.key, const RingKey(RingKind.alarm, 1));
    expect(player.played, ['builtin:puls']);
    expect(rings, 1);
    expect(events.single.type, PlatformEventType.alarmFired);
  });

  test('Schlummern stoppt Ton und meldet Endzeit', () async {
    await bridge.applySchedule([item(1, t0)]);
    await pumpEventQueue();
    await bridge.snooze(const RingKey(RingKind.alarm, 1));
    await pumpEventQueue();
    expect(bridge.ringing.value, isEmpty);
    final e = events.last;
    expect(e.type, PlatformEventType.alarmSnoozed);
    expect(e.untilUtc, t0.add(const Duration(minutes: 9)));
  });

  test('Beenden meldet alarmDismissed', () async {
    await bridge.applySchedule([item(1, t0)]);
    await pumpEventQueue();
    await bridge.dismiss(const RingKey(RingKind.alarm, 1));
    await pumpEventQueue();
    expect(events.last.type, PlatformEventType.alarmDismissed);
  });

  test('nach Standby: kurz verpasst → nachholen, lange verpasst → melden', () async {
    await bridge.applySchedule([
      item(1, t0.add(const Duration(minutes: 5))),
      item(2, t0.add(const Duration(hours: 2))),
    ]);
    // Standby: Wanduhr springt 3 h vor, Monotonuhr steht.
    clock.jumpWallClock(const Duration(hours: 2, minutes: 10));
    bridge.check();
    await pumpEventQueue();
    final types = {for (final e in events) e.id: e.type};
    expect(types[1], PlatformEventType.alarmMissed);
    expect(types[2], PlatformEventType.alarmFired);
  });

  test('erkennt Uhrsprünge', () async {
    var changes = 0;
    bridge.systemChanges.listen((_) => changes++);
    await bridge.applySchedule(const []);
    clock.jumpWallClock(const Duration(minutes: 30));
    bridge.check();
    await pumpEventQueue();
    expect(changes, 1);
  });

  test('gleiches Element wird nicht doppelt ausgelöst', () async {
    final items = [item(1, t0)];
    await bridge.applySchedule(items);
    await bridge.applySchedule(items);
    bridge.check();
    await pumpEventQueue();
    expect(events.where((e) => e.type == PlatformEventType.alarmFired), hasLength(1));
  });

  test('Timer: +1:00 aus dem Klingeln', () async {
    await bridge.applySchedule([item(4, t0, kind: RingKind.timer)]);
    await pumpEventQueue();
    expect(events.single.type, PlatformEventType.timerFired);
    await bridge.addMinute(const RingKey(RingKind.timer, 4));
    await pumpEventQueue();
    expect(events.last.type, PlatformEventType.timerAddMinute);
  });

  test('Beenden meldet das Ereignis auch, wenn das Aufräumen fehlschlägt', () async {
    final failing = DesktopBridge(
      clock: clock,
      catchUp: () => const Duration(minutes: 30),
      player: _ThrowingPlayer(),
      notificationsEnabled: false,
    );
    final got = <PlatformEvent>[];
    failing.events.listen(got.add);
    await failing.applySchedule([item(5, t0, kind: RingKind.timer)]);
    await pumpEventQueue();
    await expectLater(failing.dismiss(const RingKey(RingKind.timer, 5)), throwsStateError);
    await pumpEventQueue();
    expect(got.last.type, PlatformEventType.timerDismissed);
  });

  test('ScheduleItem: Serialisierung', () {
    final i = ScheduleItem(
      key: const RingKey(RingKind.alarm, 3),
      triggerAtUtc: t0,
      title: 'x',
      isUpcomingNotice: true,
      alarmTimeUtc: t0.add(const Duration(hours: 2)),
      volumeButtons: 'snooze',
    );
    expect(ScheduleItem.fromMap(i.toMap()), i);
  });
}
