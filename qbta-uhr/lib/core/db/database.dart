import 'dart:convert';

import 'package:drift/drift.dart';

import 'database_open.dart';

import '../../features/alarm/domain/alarm.dart';
import '../../features/clock/domain/world_clock.dart';
import '../../features/settings/domain/app_settings.dart';
import '../../features/stopwatch/domain/stopwatch_state.dart';
import '../../features/timer/domain/countdown_timer.dart';

part 'database.g.dart';

// Schema gemäß docs/PLAN.md, Abschnitt 7. Zeitpunkte als UTC-Millisekunden.

@DataClassName('AlarmRow')
class Alarms extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();
  IntColumn get weekdays => integer().withDefault(const Constant(0))();
  IntColumn get oneShotDate => integer().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get label => text().withDefault(const Constant(''))();
  TextColumn get soundId => text().withDefault(const Constant(Alarm.defaultSoundId))();
  BoolColumn get vibrate => boolean().withDefault(const Constant(true))();
  IntColumn get gradualVolumeS => integer().withDefault(const Constant(0))();
  IntColumn get snoozeMin => integer().nullable()();
  IntColumn get skipUntil => integer().nullable()();
  IntColumn get snoozedUntil => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@DataClassName('WorldClockRow')
class WorldClocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tzId => text()();
  IntColumn get cityId => integer()();
  TextColumn get displayName => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('TimerRow')
class Timers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().withDefault(const Constant(''))();
  IntColumn get durationMs => integer()();
  TextColumn get state => text().withDefault(const Constant('idle'))();
  IntColumn get endsAtUtcMs => integer().nullable()();
  IntColumn get remainingMs => integer().nullable()();
  TextColumn get soundId => text().withDefault(const Constant(CountdownTimer.defaultSoundId))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
}

@DataClassName('TimerPresetRow')
class TimerPresets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text()();
  IntColumn get durationMs => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('StopwatchRow')
class StopwatchTable extends Table {
  @override
  String get tableName => 'stopwatch';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get state => text().withDefault(const Constant('idle'))();
  IntColumn get startedAtUtcMs => integer().nullable()();
  IntColumn get accumulatedMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LapRow')
class Laps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lapIndex => integer()();
  IntColumn get lapMs => integer()();
  IntColumn get totalMs => integer()();
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Alarms, WorldClocks, Timers, TimerPresets, StopwatchTable, Laps, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Öffnet die Datenbank im privaten App-Verzeichnis (IO) bzw. im
  /// Browser-Speicher (Web).
  static Future<AppDatabase> open(String? dirPath) => openAppDatabase(dirPath);

  /// Für Tests: flüchtige Datenbank im Speicher.
  factory AppDatabase.memory() => appDatabaseMemory();

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(stopwatchTable).insert(StopwatchTableCompanion.insert());
    },
    // Zukünftige Migrationen: `onUpgrade: stepByStep(...)`; jede Stufe
    // erhält einen Test in test/core/db/.
  );

  // ---------------------------------------------------------------- Wecker

  Stream<List<Alarm>> watchAlarms() =>
      (select(alarms)..orderBy([
            (t) => OrderingTerm(expression: t.hour),
            (t) => OrderingTerm(expression: t.minute),
            (t) => OrderingTerm(expression: t.id),
          ]))
          .watch()
          .map((rows) => rows.map(_alarmFromRow).toList());

  Future<List<Alarm>> allAlarms() async => (await select(alarms).get()).map(_alarmFromRow).toList();

  Future<Alarm?> alarmById(int id) async {
    final row = await (select(alarms)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _alarmFromRow(row);
  }

  /// Legt einen Wecker an (bei `id <= 0`) oder aktualisiert ihn.
  Future<int> saveAlarm(Alarm a) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final companion = AlarmsCompanion(
      hour: Value(a.hour),
      minute: Value(a.minute),
      weekdays: Value(a.weekdays),
      oneShotDate: Value(a.oneShotDate?.millisecondsSinceEpoch),
      enabled: Value(a.enabled),
      label: Value(a.label),
      soundId: Value(a.soundId),
      vibrate: Value(a.vibrate),
      gradualVolumeS: Value(a.gradualVolumeSeconds),
      snoozeMin: Value(a.snoozeMinutes),
      skipUntil: Value(a.skipUntil?.millisecondsSinceEpoch),
      snoozedUntil: Value(a.snoozedUntil?.millisecondsSinceEpoch),
      sortOrder: Value(a.sortOrder),
      updatedAt: Value(now),
    );
    if (a.id <= 0) {
      return into(alarms).insert(companion.copyWith(createdAt: Value(now)));
    }
    await (update(alarms)..where((t) => t.id.equals(a.id))).write(companion);
    return a.id;
  }

  Future<void> deleteAlarm(int id) => (delete(alarms)..where((t) => t.id.equals(id))).go();

  static Alarm _alarmFromRow(AlarmRow r) => Alarm(
    id: r.id,
    hour: r.hour,
    minute: r.minute,
    weekdays: r.weekdays,
    oneShotDate: _utc(r.oneShotDate),
    enabled: r.enabled,
    label: r.label,
    soundId: r.soundId,
    vibrate: r.vibrate,
    gradualVolumeSeconds: r.gradualVolumeS,
    snoozeMinutes: r.snoozeMin,
    skipUntil: _utc(r.skipUntil),
    snoozedUntil: _utc(r.snoozedUntil),
    sortOrder: r.sortOrder,
  );

  // -------------------------------------------------------------- Weltuhr

  Stream<List<WorldClockEntry>> watchWorldClocks() =>
      (select(worldClocks)
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.id)]))
          .watch()
          .map((rows) => rows.map(_worldClockFromRow).toList());

  Future<List<WorldClockEntry>> allWorldClocks() async => (await (select(
    worldClocks,
  )..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get()).map(_worldClockFromRow).toList();

  Future<int> addWorldClock({required String tzId, required int cityId, required String name}) async {
    final maxOrder = worldClocks.sortOrder.max();
    final current = await (selectOnly(worldClocks)..addColumns([maxOrder])).map((r) => r.read(maxOrder)).getSingle();
    return into(worldClocks).insert(
      WorldClocksCompanion.insert(tzId: tzId, cityId: cityId, displayName: name, sortOrder: Value((current ?? -1) + 1)),
    );
  }

  Future<void> deleteWorldClock(int id) => (delete(worldClocks)..where((t) => t.id.equals(id))).go();

  /// Speichert eine neue Reihenfolge (Liste der IDs).
  Future<void> reorderWorldClocks(List<int> ids) => transaction(() async {
    for (var i = 0; i < ids.length; i++) {
      await (update(worldClocks)..where((t) => t.id.equals(ids[i]))).write(WorldClocksCompanion(sortOrder: Value(i)));
    }
  });

  static WorldClockEntry _worldClockFromRow(WorldClockRow r) =>
      WorldClockEntry(id: r.id, timeZone: r.tzId, cityId: r.cityId, cityName: r.displayName, sortOrder: r.sortOrder);

  // ---------------------------------------------------------------- Timer

  Stream<List<CountdownTimer>> watchTimers() =>
      (select(timers)..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.id)]))
          .watch()
          .map((rows) => rows.map(_timerFromRow).toList());

  Future<List<CountdownTimer>> allTimers() async =>
      (await (select(
            timers,
          )..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.id)])).get())
          .map(_timerFromRow)
          .toList();

  Future<CountdownTimer?> timerById(int id) async {
    final row = await (select(timers)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _timerFromRow(row);
  }

  Future<int> saveTimer(CountdownTimer t) async {
    final companion = TimersCompanion(
      label: Value(t.label),
      durationMs: Value(t.duration.inMilliseconds),
      state: Value(t.status.name),
      endsAtUtcMs: Value(t.endsAtUtc?.millisecondsSinceEpoch),
      remainingMs: Value(t.remaining?.inMilliseconds),
      soundId: Value(t.soundId),
      sortOrder: Value(t.sortOrder),
    );
    if (t.id <= 0) {
      return into(timers).insert(companion.copyWith(createdAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch)));
    }
    await (update(timers)..where((x) => x.id.equals(t.id))).write(companion);
    return t.id;
  }

  Future<void> deleteTimer(int id) => (delete(timers)..where((t) => t.id.equals(id))).go();

  static CountdownTimer _timerFromRow(TimerRow r) => CountdownTimer(
    id: r.id,
    label: r.label,
    duration: Duration(milliseconds: r.durationMs),
    status: TimerStatus.values.firstWhere((s) => s.name == r.state, orElse: () => TimerStatus.idle),
    endsAtUtc: _utc(r.endsAtUtcMs),
    remaining: r.remainingMs == null ? null : Duration(milliseconds: r.remainingMs!),
    soundId: r.soundId,
    sortOrder: r.sortOrder,
  );

  Stream<List<TimerPreset>> watchTimerPresets() =>
      (select(
        timerPresets,
      )..orderBy([(t) => OrderingTerm(expression: t.sortOrder), (t) => OrderingTerm(expression: t.id)])).watch().map(
        (rows) => rows
            .map(
              (r) => TimerPreset(
                id: r.id,
                label: r.label,
                duration: Duration(milliseconds: r.durationMs),
              ),
            )
            .toList(),
      );

  Future<int> addTimerPreset(String label, Duration d) =>
      into(timerPresets).insert(TimerPresetsCompanion.insert(label: label, durationMs: d.inMilliseconds));

  Future<void> deleteTimerPreset(int id) => (delete(timerPresets)..where((t) => t.id.equals(id))).go();

  // ------------------------------------------------------------- Stoppuhr

  Future<StopwatchState> loadStopwatch() async {
    final row = await (select(stopwatchTable)..where((t) => t.id.equals(1))).getSingleOrNull();
    final lapRows = await (select(laps)..orderBy([(t) => OrderingTerm.desc(t.lapIndex)])).get();
    final lapList = lapRows
        .map(
          (r) => Lap(
            index: r.lapIndex,
            lapTime: Duration(milliseconds: r.lapMs),
            totalTime: Duration(milliseconds: r.totalMs),
          ),
        )
        .toList();
    if (row == null) return StopwatchState(laps: lapList);
    return StopwatchState(
      status: StopwatchStatus.values.firstWhere((s) => s.name == row.state, orElse: () => StopwatchStatus.idle),
      startedAtUtc: _utc(row.startedAtUtcMs),
      accumulated: Duration(milliseconds: row.accumulatedMs),
      laps: lapList,
    );
  }

  Future<void> saveStopwatch(StopwatchState s) => transaction(() async {
    await into(stopwatchTable).insertOnConflictUpdate(
      StopwatchTableCompanion(
        id: const Value(1),
        state: Value(s.status.name),
        startedAtUtcMs: Value(s.startedAtUtc?.millisecondsSinceEpoch),
        accumulatedMs: Value(s.accumulated.inMilliseconds),
      ),
    );
    final stored = await (selectOnly(
      laps,
    )..addColumns([laps.id.count()])).map((r) => r.read(laps.id.count())).getSingle();
    if (s.laps.isEmpty) {
      await delete(laps).go();
    } else if (s.laps.length > (stored ?? 0)) {
      // Neue Runden stehen vorne in der Liste.
      final newLaps = s.laps.take(s.laps.length - (stored ?? 0));
      await batch((b) {
        b.insertAll(laps, [
          for (final l in newLaps)
            LapsCompanion.insert(
              lapIndex: l.index,
              lapMs: l.lapTime.inMilliseconds,
              totalMs: l.totalTime.inMilliseconds,
            ),
        ]);
      });
    }
  });

  // ---------------------------------------------------------- Einstellungen

  Future<AppSettings> loadSettings() async {
    final rows = await select(settings).get();
    return AppSettings.fromMap({for (final r in rows) r.key: jsonDecode(r.value)});
  }

  Future<void> saveSettings(AppSettings s) => batch((b) {
    b.insertAllOnConflictUpdate(settings, [
      for (final e in s.toMap().entries) SettingsCompanion.insert(key: e.key, value: jsonEncode(e.value)),
    ]);
  });

  // ------------------------------------------------------- Alles löschen

  Future<void> wipeAll() => transaction(() async {
    for (final t in allTables) {
      await delete(t).go();
    }
    await into(stopwatchTable).insert(StopwatchTableCompanion.insert());
  });

  static DateTime? _utc(int? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}
