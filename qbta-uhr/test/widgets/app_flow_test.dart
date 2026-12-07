import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/features/alarm/domain/alarm.dart';
import 'package:qbta_uhr/features/clock/ui/clock_page.dart';
import 'package:qbta_uhr/features/settings/domain/app_settings.dart';
import 'package:qbta_uhr/features/timer/domain/countdown_timer.dart';

import '../helpers.dart';
import 'test_app.dart';

void main() {
  late TestApp app;

  setUp(() => app = TestApp.create());
  tearDown(() => app.dispose());

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> start(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
    Size size = const Size(420, 800),
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    setPhysicalSize(tester, size);
    await tester.pumpWidget(app.build(settings: settings));
    await tester.pumpAndSettle();
    // Auch bei fehlschlagenden Erwartungen Timer der Oberfläche beenden.
    addTearDown(() => finish(tester));
  }

  testWidgets('Navigation über alle vier Bereiche', (tester) async {
    await start(tester);
    expect(find.text('Uhr'), findsWidgets);
    expect(find.text('10:30', findRichText: true), findsOneWidget);
    expect(find.text('Montag, 5. Oktober'), findsOneWidget);

    await tester.tap(find.text('Wecker').last);
    await tester.pumpAndSettle();
    expect(find.text('Keine Wecker'), findsOneWidget);

    await tester.tap(find.text('Timer').last);
    await tester.pumpAndSettle();
    expect(find.text('00h', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Stoppuhr').last);
    await tester.pumpAndSettle();
    expect(find.text('00:00.00'), findsOneWidget);
  });

  testWidgets('Weckerliste zeigt Wiederholung und nächsten Wecker', (tester) async {
    await tester.runAsync(() async {
      await app.db.saveAlarm(const Alarm(id: 0, hour: 6, minute: 45, weekdays: Weekdays.workdays, label: 'Arbeit'));
    });
    await start(tester, settings: const AppSettings(startTab: 0));
    expect(find.text('06:45', findRichText: true), findsOneWidget);
    expect(find.text('Arbeit'), findsOneWidget);
    expect(find.text('Werktags'), findsOneWidget);
    expect(find.text('Nächster Wecker in 20 Std. 15 Min.'), findsOneWidget);

    // Aufklappen zeigt Details.
    await tester.tap(find.byTooltip('Aufklappen'));
    await tester.pumpAndSettle();
    expect(find.text('Nächsten überspringen'), findsOneWidget);
  });

  testWidgets('Timer per Ziffernblock starten', (tester) async {
    await start(tester, settings: const AppSettings(startTab: 2));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('0'));
    await tester.pump();
    expect(find.text('01m', findRichText: true), findsOneWidget);
    expect(find.text('30s', findRichText: true), findsOneWidget);
    await tester.pumpAndSettle(); // Start-Knopf wird eingeblendet
    // Echte Datenbankzugriffe brauchen echte Zeit (runAsync).
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip('Starten'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    // Laufender Timer animiert dauerhaft – daher kein pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final timers = await tester.runAsync(app.db.allTimers);
    expect(timers!.single.status, TimerStatus.running);
    expect(timers.single.duration, const Duration(minutes: 1, seconds: 30));
    expect(find.text('1:30'), findsOneWidget);
  });

  testWidgets('Timer: Tastatureingabe auf dem Desktop', (tester) async {
    await start(tester, settings: const AppSettings(startTab: 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit5);
    await tester.pump();
    expect(find.text('45s', findRichText: true), findsOneWidget);
  });

  testWidgets('Desktop: mehrere Timer mit Mausrad und Seitenpunkten durchblättern', (tester) async {
    await tester.runAsync(() async {
      await app.db.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 3), label: 'Eier'));
      await app.db.saveTimer(const CountdownTimer(id: 0, duration: Duration(minutes: 5), label: 'Tee', sortOrder: 1));
    });
    await start(tester, settings: const AppSettings(startTab: 2));
    expect(find.text('Eier'), findsOneWidget);
    expect(find.text('Tee'), findsNothing);

    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(tester.getCenter(find.text('Eier'))));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 120)));
    await tester.pumpAndSettle();
    expect(find.text('Tee'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('1 / 2'));
    await tester.pumpAndSettle();
    expect(find.text('Eier'), findsOneWidget);
  });

  Future<List<String>> cities() async => (await app.db.allWorldClocks()).map((e) => e.cityName).toList();

  testWidgets('Weltuhr: Stadt wegwischen und wiederherstellen', (tester) async {
    await tester.runAsync(() async {
      await app.db.addWorldClock(tzId: 'Asia/Tokyo', cityId: 1, name: 'Tokio');
      await app.db.addWorldClock(tzId: 'Europe/London', cityId: 2, name: 'London');
    });
    await start(tester);
    // Wischen nach rechts (wie nach links) entfernt die Stadt.
    await tester.runAsync(() async {
      await tester.drag(find.text('Tokio'), const Offset(400, 0));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Tokio'), findsNothing);
    expect(await tester.runAsync(cities), ['London']);

    await tester.runAsync(() async {
      await tester.tap(find.text('Rückgängig'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(await tester.runAsync(cities), ['Tokio', 'London']);
  });

  testWidgets('Weltuhr: Stadt per Klick und Menü entfernen', (tester) async {
    await tester.runAsync(() => app.db.addWorldClock(tzId: 'Asia/Tokyo', cityId: 1, name: 'Tokio'));
    await start(tester);
    await tester.tap(find.text('Tokio'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Entfernen'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Tokio'), findsNothing);
    expect(await tester.runAsync(cities), isEmpty);
  });

  testWidgets('Desktop ohne Städte: Uhr mittig im Fenster', (tester) async {
    await start(tester, size: const Size(1200, 800));
    final clock = tester.getCenter(find.byType(MainClock));
    final body = tester.getRect(find.byType(ClockPage));
    expect(clock.dx, closeTo(body.center.dx, 1));
    expect(clock.dy, closeTo(body.center.dy, 1));
  });

  testWidgets('Breites Fenster: Timer als Kacheln nebeneinander', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 3; i++) {
        await app.db.saveTimer(
          CountdownTimer(
            id: 0,
            duration: Duration(minutes: i + 1),
            label: 'T$i',
            sortOrder: i,
          ),
        );
      }
    });
    await start(tester, settings: const AppSettings(startTab: 2), size: const Size(1600, 900));
    expect(find.byType(PageView), findsNothing);
    final tops = [for (var i = 0; i < 3; i++) tester.getTopLeft(find.text('T$i'))];
    expect(tops.map((o) => o.dy).toSet(), hasLength(1));
    expect(tops[0].dx < tops[1].dx && tops[1].dx < tops[2].dx, isTrue);
  });

  testWidgets('Stoppuhr: Start, Runde, Pause', (tester) async {
    await start(tester, settings: const AppSettings(startTab: 3));
    await tester.tap(find.byTooltip('Starten'));
    await tester.pump();
    app.clock.advance(const Duration(seconds: 2, milliseconds: 500));
    await tester.tap(find.byTooltip('Runde'));
    await tester.pump();
    app.clock.advance(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Pausieren'));
    await tester.pump();
    expect(find.text('00:03.50'), findsOneWidget);
    expect(find.text('# 1'), findsOneWidget);
    expect(find.text('00:02.50'), findsNWidgets(2));
  });
}
