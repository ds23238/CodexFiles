@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/app/providers.dart';
import 'package:qbta_uhr/core/l10n/gen/app_localizations.dart';
import 'package:qbta_uhr/core/platform/platform_bridge.dart';
import 'package:qbta_uhr/features/alarm/domain/alarm.dart';
import 'package:qbta_uhr/features/alarm/ui/ringing_screen.dart';
import 'package:qbta_uhr/features/settings/domain/app_settings.dart';
import 'package:qbta_uhr/features/stopwatch/domain/stopwatch_state.dart';
import 'package:qbta_uhr/features/timer/domain/countdown_timer.dart';
import 'package:qbta_uhr/ui/theme/app_theme.dart';

import '../helpers.dart';
import '../widgets/test_app.dart';

/// Golden-Tests (docs/PLAN.md, Abschnitt 12): ein Satz Referenzbilder für
/// alle Plattformen. Aktualisieren: flutter test --tags golden --update-goldens
void main() {
  late TestApp app;

  setUpAll(loadAppFonts);
  setUp(() => app = TestApp.create());
  tearDown(() => app.dispose());

  Future<void> shot(
    WidgetTester tester,
    String name, {
    AppSettings settings = const AppSettings(),
    StopwatchState stopwatch = const StopwatchState(),
    Size size = const Size(412, 860),
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    setPhysicalSize(tester, size);
    await tester.pumpWidget(app.build(settings: settings, stopwatch: stopwatch));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    await app.db.saveAlarm(const Alarm(id: 0, hour: 6, minute: 45, weekdays: Weekdays.workdays, label: 'Arbeit'));
    await app.db.saveAlarm(const Alarm(id: 0, hour: 9, minute: 30, weekdays: Weekdays.weekend));
    await app.db.saveAlarm(const Alarm(id: 0, hour: 22, minute: 0, enabled: false, label: 'Tabletten'));
    await app.db.addWorldClock(tzId: 'Asia/Tokyo', cityId: 1850147, name: 'Tokio');
    await app.db.addWorldClock(tzId: 'America/New_York', cityId: 5128581, name: 'New York City');
    await app.db.addWorldClock(tzId: 'Australia/Sydney', cityId: 2147714, name: 'Sydney');
  });

  testWidgets('Uhr – hell', (tester) async {
    await seed(tester);
    await shot(tester, 'clock_light');
  });

  testWidgets('Uhr – dunkel, analog', (tester) async {
    await seed(tester);
    await shot(
      tester,
      'clock_dark_analog',
      settings: const AppSettings(themeMode: AppThemeMode.dark, clockStyle: ClockStyle.analog),
    );
  });

  testWidgets('Wecker – hell', (tester) async {
    await seed(tester);
    await shot(tester, 'alarms_light', settings: const AppSettings(startTab: 0));
  });

  testWidgets('Timer – Ziffernblock, dunkel', (tester) async {
    await shot(tester, 'timer_dark', settings: const AppSettings(startTab: 2, themeMode: AppThemeMode.dark));
  });

  testWidgets('Timer – Karte, dunkel', (tester) async {
    await tester.runAsync(() async {
      await app.db.saveTimer(const CountdownTimer(id: 0, duration: Duration(hours: 1)));
    });
    await shot(tester, 'timer_card_dark', settings: const AppSettings(startTab: 2, themeMode: AppThemeMode.dark));
  });

  testWidgets('Timer – Karte im niedrigen Desktop-Fenster (420 × 720)', (tester) async {
    await tester.runAsync(() async {
      await app.db.saveTimer(
        const CountdownTimer(
          id: 0,
          duration: Duration(minutes: 10),
        ).start(testNow.subtract(const Duration(seconds: 6))).pause(testNow),
      );
    });
    await shot(tester, 'timer_card_short_window', settings: const AppSettings(startTab: 2), size: const Size(420, 720));
  });

  testWidgets('Timer – mehrere, einer läuft', (tester) async {
    await tester.runAsync(() async {
      await app.db.saveTimer(
        const CountdownTimer(
          id: 0,
          duration: Duration(minutes: 5),
          label: 'Nudeln',
        ).start(testNow.subtract(const Duration(minutes: 2, seconds: 15))).pause(testNow),
      );
      await app.db.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 7), sortOrder: 1));
    });
    await shot(tester, 'timer_cards_light', settings: const AppSettings(startTab: 2));
  });

  testWidgets('Stoppuhr mit Runden', (tester) async {
    final t0 = testNow.subtract(const Duration(minutes: 3));
    var sw = const StopwatchState().start(t0);
    for (final s in [41, 83, 131]) {
      sw = sw.lap(t0.add(Duration(seconds: s, milliseconds: s * 7)));
    }
    sw = sw.pause(t0.add(const Duration(seconds: 158, milliseconds: 420)));
    await shot(tester, 'stopwatch_light', settings: const AppSettings(startTab: 3), stopwatch: sw);
  });

  testWidgets('Uhr – breites Fenster (Navigation Rail)', (tester) async {
    await seed(tester);
    await shot(tester, 'clock_expanded', size: const Size(1100, 720));
  });

  group('Breites Fenster 1593 × 900', () {
    const wide = Size(1593, 900);
    const dark = AppSettings(themeMode: AppThemeMode.dark);

    testWidgets('Uhr, analog', (tester) async {
      await seed(tester);
      await shot(tester, 'wide_clock', size: wide, settings: dark.withValue('clockStyle', 'analog'));
    });

    testWidgets('Uhr ohne Städte, mittig', (tester) async {
      await shot(tester, 'wide_clock_no_cities', size: wide, settings: dark);
    });

    testWidgets('Wecker im Raster', (tester) async {
      await seed(tester);
      await tester.runAsync(() async {
        await app.db.saveAlarm(const Alarm(id: 0, hour: 5, minute: 50, weekdays: Weekdays.all, label: 'Laufen'));
        await app.db.saveAlarm(const Alarm(id: 0, hour: 13, minute: 15, label: 'Mittag'));
      });
      await shot(tester, 'wide_alarms', size: wide, settings: dark.withValue('startTab', 0));
    });

    testWidgets('Timer als Kacheln', (tester) async {
      await tester.runAsync(() async {
        await app.db.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 10)));
        await app.db.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 3), sortOrder: 1));
        await app.db.saveTimer(
          const CountdownTimer(id: 0, duration: Duration(minutes: 25), label: 'Pizza', sortOrder: 2),
        );
      });
      await shot(tester, 'wide_timer', size: wide, settings: dark.withValue('startTab', 2));
    });

    testWidgets('Stoppuhr mit Runden', (tester) async {
      final t0 = testNow.subtract(const Duration(minutes: 1));
      var sw = const StopwatchState().start(t0);
      for (final ms in [2130, 3840, 6270, 9110, 10440]) {
        sw = sw.lap(t0.add(Duration(milliseconds: ms)));
      }
      sw = sw.pause(t0.add(const Duration(milliseconds: 11370)));
      await shot(tester, 'wide_stopwatch', size: wide, settings: dark.withValue('startTab', 3), stopwatch: sw);
    });
  });

  testWidgets('Farbschema Grün – Wecker', (tester) async {
    await seed(tester);
    await shot(
      tester,
      'alarms_green_dark',
      settings: const AppSettings(startTab: 0, colorScheme: ColorSchemeChoice.green, themeMode: AppThemeMode.dark),
    );
  });

  testWidgets('Weckbildschirm', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    setPhysicalSize(tester, const Size(412, 860));
    final item = ScheduleItem(key: const RingKey(RingKind.alarm, 1), triggerAtUtc: testNow, title: 'Arbeit');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [wallClockProvider.overrideWithValue(app.clock)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(schemeFor(ColorSchemeChoice.qbta, Brightness.light)),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RingingScreen(item: item, onDismiss: () {}, onSnooze: () {}, onAddMinute: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ringing_light.png'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
