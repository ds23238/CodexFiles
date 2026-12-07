import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/db/database.dart';
import 'package:qbta_uhr/features/alarm/domain/alarm.dart';
import 'package:qbta_uhr/features/settings/domain/app_settings.dart';
import 'package:qbta_uhr/features/stopwatch/domain/stopwatch_state.dart';
import 'package:qbta_uhr/features/timer/domain/countdown_timer.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  test('Wecker: Speichern, Laden, Ändern, Löschen', () async {
    final a = Alarm(
      id: 0,
      hour: 6,
      minute: 45,
      weekdays: Weekdays.workdays,
      label: 'Früh',
      soundId: 'builtin:lichtung',
      vibrate: false,
      gradualVolumeSeconds: 30,
      snoozeMinutes: 5,
      skipUntil: utc(2026, 10, 6, 4, 45),
    );
    final id = await db.saveAlarm(a);
    expect(await db.alarmById(id), a.copyWith(id: id));
    await db.saveAlarm(a.copyWith(id: id, enabled: false));
    expect((await db.alarmById(id))!.enabled, isFalse);
    await db.deleteAlarm(id);
    expect(await db.allAlarms(), isEmpty);
  });

  test('Wecker-Stream ist nach Uhrzeit sortiert', () async {
    await db.saveAlarm(const Alarm(id: 0, hour: 9, minute: 0));
    await db.saveAlarm(const Alarm(id: 0, hour: 6, minute: 30));
    final list = await db.watchAlarms().first;
    expect(list.map((a) => a.hour), [6, 9]);
  });

  test('Timer: Roundtrip aller Zustände', () async {
    final t0 = utc(2026, 1, 1);
    final running = const CountdownTimer(id: 0, duration: Duration(minutes: 3), label: 'Tee').start(t0);
    final id = await db.saveTimer(running);
    expect(await db.timerById(id), isA<CountdownTimer>().having((t) => t.endsAtUtc, 'endsAt', running.endsAtUtc));
    await db.saveTimer((await db.timerById(id))!.pause(t0.add(const Duration(minutes: 1))));
    final paused = (await db.timerById(id))!;
    expect(paused.status, TimerStatus.paused);
    expect(paused.remaining, const Duration(minutes: 2));
  });

  test('Stoppuhr inkl. Runden', () async {
    final t0 = utc(2026, 1, 1);
    var sw = const StopwatchState().start(t0).lap(t0.add(const Duration(seconds: 5)));
    await db.saveStopwatch(sw);
    sw = sw.lap(t0.add(const Duration(seconds: 7)));
    await db.saveStopwatch(sw);
    final loaded = await db.loadStopwatch();
    expect(loaded.status, StopwatchStatus.running);
    expect(loaded.startedAtUtc, t0);
    expect(loaded.laps, sw.laps);
    await db.saveStopwatch(sw.reset());
    expect((await db.loadStopwatch()).laps, isEmpty);
  });

  test('Einstellungen', () async {
    expect((await db.loadSettings()).snoozeMinutes, 10);
    await db.saveSettings(
      const AppSettings(snoozeMinutes: 5, clockStyle: ClockStyle.analog, homeTimeZone: 'Asia/Tokyo'),
    );
    final s = await db.loadSettings();
    expect(s.snoozeMinutes, 5);
    expect(s.clockStyle, ClockStyle.analog);
    expect(s.homeTimeZone, 'Asia/Tokyo');
  });

  test('Weltuhr: Hinzufügen und Sortieren', () async {
    final a = await db.addWorldClock(tzId: 'Asia/Tokyo', cityId: 1, name: 'Tokio');
    final b = await db.addWorldClock(tzId: 'America/New_York', cityId: 2, name: 'New York');
    await db.reorderWorldClocks([b, a]);
    expect((await db.allWorldClocks()).map((e) => e.cityName), ['New York', 'Tokio']);
  });

  test('Alles löschen', () async {
    await db.saveAlarm(const Alarm(id: 0, hour: 1, minute: 0));
    await db.saveSettings(const AppSettings(snoozeMinutes: 3));
    await db.wipeAll();
    expect(await db.allAlarms(), isEmpty);
    expect((await db.loadSettings()).snoozeMinutes, 10);
    expect((await db.loadStopwatch()).status, StopwatchStatus.idle);
  });

  test('AppSettings: unbekannte/ungültige Werte fallen auf Standard zurück', () {
    final s = AppSettings.fromMap({'themeMode': 'neon', 'snoozeMinutes': 99, 'alarmVolume': 3});
    expect(s.themeMode, AppThemeMode.system);
    expect(s.snoozeMinutes, 30);
    expect(s.alarmVolume, 1.0);
  });
}
