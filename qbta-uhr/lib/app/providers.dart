import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/db/database.dart';
import '../core/platform/android/android_bridge.dart';
import '../core/platform/platform_bridge.dart';
import '../core/platform/platform_compat.dart';
import '../core/time/clock.dart';
import '../features/alarm/domain/alarm.dart';
import '../features/clock/data/city_repository.dart';
import '../features/clock/domain/world_clock.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/stopwatch/domain/stopwatch_state.dart';
import '../features/timer/domain/countdown_timer.dart';
import 'coordinator.dart';

/// Wird in `main()` überschrieben.
final dbProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('dbProvider'));
final bridgeProvider = Provider<PlatformBridge>((ref) => throw UnimplementedError('bridgeProvider'));
final coordinatorProvider = Provider<Coordinator>((ref) => throw UnimplementedError('coordinatorProvider'));
final wallClockProvider = Provider<Clock>((ref) => SystemClock());
final sessionClockProvider = Provider<Clock>((ref) => SessionClock(ref.watch(wallClockProvider)));
final cityRepositoryProvider = Provider<CityRepository>((ref) => CityRepository());

/// Aktuelle lokale Zeitzone; wird bei Zeitzonenwechsel aktualisiert.
final localZoneProvider = NotifierProvider<LocalZone, tz.Location>(LocalZone.new);

class LocalZone extends Notifier<tz.Location> {
  @override
  tz.Location build() => tz.local;

  void set(tz.Location location) {
    tz.setLocalLocation(location);
    state = location;
  }
}

/// Einstellungen. Startwert wird in `main()` geladen und überschrieben.
final initialSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> set(AppSettings Function(AppSettings) change) async {
    state = change(state);
    await ref.read(coordinatorProvider).saveSettings(state);
  }

  Future<void> setValue(String key, Object? value) => set((s) => s.withValue(key, value));

  /// Nach Import oder Löschen neu laden.
  Future<void> reload() async => state = await ref.read(dbProvider).loadSettings();
}

final alarmsProvider = StreamProvider<List<Alarm>>((ref) => ref.watch(dbProvider).watchAlarms());
final worldClocksProvider = StreamProvider<List<WorldClockEntry>>((ref) => ref.watch(dbProvider).watchWorldClocks());
final timersProvider = StreamProvider<List<CountdownTimer>>((ref) => ref.watch(dbProvider).watchTimers());
final timerPresetsProvider = StreamProvider<List<TimerPreset>>((ref) => ref.watch(dbProvider).watchTimerPresets());

/// Stoppuhr. Startwert wird in `main()` geladen und überschrieben.
final initialStopwatchProvider = Provider<StopwatchState>((ref) => const StopwatchState());

final stopwatchProvider = NotifierProvider<StopwatchController, StopwatchState>(StopwatchController.new);

class StopwatchController extends Notifier<StopwatchState> {
  @override
  StopwatchState build() {
    final sub = ref.read(coordinatorProvider).stopwatchChanges.listen((s) => state = s);
    ref.onDispose(sub.cancel);
    return ref.watch(initialStopwatchProvider);
  }

  DateTime get _now => ref.read(sessionClockProvider).nowUtc();

  void toggle() => _set(state.status == StopwatchStatus.running ? state.pause(_now) : state.start(_now));

  void lap() => _set(state.lap(_now));

  void reset() => _set(state.reset());

  void _set(StopwatchState s) {
    state = s;
    unawaited(ref.read(coordinatorProvider).saveStopwatch(s));
  }
}

/// Aktiver Tab der Hauptnavigation.
final tabProvider = NotifierProvider<MainTabController, int>(MainTabController.new);

class MainTabController extends Notifier<int> {
  @override
  int build() => ref.read(initialSettingsProvider).startTab;

  void select(int index) => state = index;
}

/// Akzentfarbe des Systems (Material You, Android 12+), sonst `null`.
final systemAccentProvider = FutureProvider<Color?>((ref) async {
  if (!isAndroidPlatform) return null;
  final value = await AndroidBridge.systemAccentColor();
  return value == null ? null : Color(value);
});
