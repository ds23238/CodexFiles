import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qbta_uhr/app/app.dart';
import 'package:qbta_uhr/app/coordinator.dart';
import 'package:qbta_uhr/app/providers.dart';
import 'package:qbta_uhr/core/db/database.dart';
import 'package:qbta_uhr/core/platform/platform_bridge.dart';
import 'package:qbta_uhr/core/time/clock.dart';
import 'package:qbta_uhr/features/settings/domain/app_settings.dart';
import 'package:qbta_uhr/features/stopwatch/domain/stopwatch_state.dart';
import 'package:timezone/timezone.dart' as tz;

import '../helpers.dart';

/// Montag, 5. Oktober 2026, 10:30 MESZ – feste Zeit für reproduzierbare Bilder.
final testNow = utc(2026, 10, 5, 8, 30);

class TestApp {
  TestApp._(this.db, this.bridge, this.clock, this.coordinator);

  static TestApp create() {
    tz.setLocalLocation(zone('Europe/Berlin'));
    final db = AppDatabase.memory();
    final bridge = NoopBridge();
    final clock = FakeClock(testNow);
    final coordinator = Coordinator(
      db: db,
      bridge: bridge,
      wallClock: clock,
      sessionClock: clock,
      location: () => tz.local,
      strings: const CoordinatorStrings(alarm: 'Wecker', timer: 'Timer', stopwatch: 'Stoppuhr'),
    );
    return TestApp._(db, bridge, clock, coordinator);
  }

  final AppDatabase db;
  final NoopBridge bridge;
  final FakeClock clock;
  final Coordinator coordinator;

  Widget build({AppSettings settings = const AppSettings(), StopwatchState stopwatch = const StopwatchState()}) =>
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(db),
          bridgeProvider.overrideWithValue(bridge),
          coordinatorProvider.overrideWithValue(coordinator),
          wallClockProvider.overrideWithValue(clock),
          sessionClockProvider.overrideWithValue(clock),
          initialSettingsProvider.overrideWithValue(settings),
          initialStopwatchProvider.overrideWithValue(stopwatch),
        ],
        child: const QbtaApp(),
      );

  Future<void> dispose() async {
    await coordinator.dispose();
    await db.close();
  }
}
