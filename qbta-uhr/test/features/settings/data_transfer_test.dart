import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/db/database.dart';
import 'package:qbta_uhr/features/alarm/domain/alarm.dart';
import 'package:qbta_uhr/features/settings/data/data_transfer.dart';
import 'package:qbta_uhr/features/settings/domain/app_settings.dart';

void main() {
  late AppDatabase source;
  late AppDatabase target;
  // Zwei getrennte In-Memory-Datenbanken sind hier gewollt.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    source = AppDatabase.memory();
    target = AppDatabase.memory();
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('Export → Import (ersetzen)', () async {
    await source.saveAlarm(const Alarm(id: 0, hour: 7, minute: 15, weekdays: Weekdays.workdays, label: 'Job'));
    await source.saveAlarm(const Alarm(id: 0, hour: 9, minute: 0, soundId: 'file:/privat/ton.mp3'));
    await source.addWorldClock(tzId: 'Asia/Tokyo', cityId: 1850147, name: 'Tokio');
    await source.addTimerPreset('Eier', const Duration(minutes: 7));
    await source.saveSettings(const AppSettings(snoozeMinutes: 7, timerSoundId: 'file:/x.wav'));

    final json = await DataTransfer.export(source);
    expect(jsonDecode(json), containsPair('format', 'qbta-uhr-export'));

    await target.saveAlarm(const Alarm(id: 0, hour: 1, minute: 1));
    await DataTransfer.import(target, json, replace: true);
    final alarms = await target.allAlarms();
    expect(alarms.map((a) => a.label), ['Job', '']);
    // Eigene Tondateien werden nicht übertragen.
    expect(alarms[1].soundId, Alarm.defaultSoundId);
    expect((await target.allWorldClocks()).single.timeZone, 'Asia/Tokyo');
    final s = await target.loadSettings();
    expect(s.snoozeMinutes, 7);
    expect(s.timerSoundId, const AppSettings().timerSoundId);
  });

  test('Import (ergänzen) behält vorhandene Daten', () async {
    await source.saveAlarm(const Alarm(id: 0, hour: 7, minute: 0));
    await target.saveAlarm(const Alarm(id: 0, hour: 8, minute: 0));
    await DataTransfer.import(target, await DataTransfer.export(source), replace: false);
    expect(await target.allAlarms(), hasLength(2));
  });

  test('ungültige Dateien werden abgelehnt, nichts wird verändert', () async {
    await target.saveAlarm(const Alarm(id: 0, hour: 8, minute: 0));
    for (final bad in [
      'kein json',
      '{"format":"anders"}',
      '{"format":"qbta-uhr-export","version":99}',
      '{"format":"qbta-uhr-export","version":1,"alarms":[{"hour":25,"minute":0}]}',
    ]) {
      await expectLater(DataTransfer.import(target, bad, replace: true), throwsFormatException);
    }
    expect(await target.allAlarms(), hasLength(1));
  });
}
