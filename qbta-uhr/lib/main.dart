import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'app/desktop_shell.dart';
import 'app/providers.dart';
import 'app/ringing_app.dart';
import 'core/platform/android/android_bridge.dart';
import 'core/platform/desktop/desktop_bridge.dart';
import 'core/platform/platform_bridge.dart';
import 'core/platform/platform_compat.dart';
import 'core/time/time_zones.dart';
import 'core/util/app_paths.dart';
import 'core/util/format.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  final desktop = isDesktopPlatform;
  final background = args.contains(DesktopShell.backgroundArg);

  DesktopShell? shell;
  if (desktop) {
    final dataDirPath = await appDataDirectoryPath();
    final first = await DesktopShell.ensureSingleInstance(
      dataDirPath,
      onShowRequest: () => unawaited(shell?.showWindow()),
      onReplaceRequest: () => shell == null ? DesktopShell.exitProcess() : unawaited(shell.quit(replaced: true)),
    );
    if (!first) DesktopShell.exitProcess();
    await DesktopShell.initWindow(hidden: background, title: systemLocalizations().appName);
    await DesktopShell.setupNotifications();
  }

  late final ProviderContainer container;
  final services = await createServices(
    bridgeFactory: (settings, wall) {
      if (isAndroidPlatform) return AndroidBridge();
      if (desktop) {
        return DesktopBridge(
          clock: wall,
          catchUp: () => Duration(minutes: container.read(settingsProvider).missedCatchUpMinutes),
          onRing: () async => shell?.bringToFrontForRinging(),
          onTooltip: (state) => unawaited(shell?.updateTooltip(state, describeOngoing)),
        );
      }
      return NoopBridge();
    },
  );

  container = ProviderContainer(
    overrides: [
      dbProvider.overrideWithValue(services.db),
      bridgeProvider.overrideWithValue(services.bridge),
      coordinatorProvider.overrideWithValue(services.coordinator),
      wallClockProvider.overrideWithValue(services.wallClock),
      sessionClockProvider.overrideWithValue(services.sessionClock),
      initialSettingsProvider.overrideWithValue(services.settings),
      initialStopwatchProvider.overrideWithValue(await services.db.loadStopwatch()),
    ],
  );

  if (desktop) {
    shell = DesktopShell(closeToTray: () => container.read(settingsProvider).closeToTray, onQuit: () async => true);
    await shell.start();
    await shell.initTray(nativeStrings(systemLocalizations()).values);
    await DesktopShell.setLaunchAtStartup(services.settings.launchAtStartup);
    // Zeitzonenwechsel erkennen (Desktop meldet ihn nicht aktiv).
    Timer.periodic(const Duration(minutes: 1), (_) async {
      if (await refreshLocalTimeZone()) {
        container.read(localZoneProvider.notifier).set(currentZone());
        await services.coordinator.reconcile();
      }
    });
  }

  await services.coordinator.start();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: QbtaApp(shell: shell),
    ),
  );
}

/// Tooltip-Text des Tray-Symbols.
String describeOngoing(OngoingState s) {
  final l = systemLocalizations();
  final parts = <String>[l.appName];
  final now = DateTime.now().toUtc();
  for (final t in s.timers) {
    final left = t.paused ? (t.remaining ?? Duration.zero) : t.endsAtUtc!.difference(now);
    parts.add('${t.title}: ${formatCountdown(left)}');
  }
  if (s.stopwatch != null) parts.add(l.tabStopwatch);
  return parts.join('\n');
}

// ------------------------------------------------- Android-Einstiegspunkte

/// Weckbildschirm (gestartet von `RingingActivity`).
@pragma('vm:entry-point')
Future<void> ringingMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runRingingApp();
}

/// Hintergrundverarbeitung ohne UI (gestartet von `BackgroundRunner`).
@pragma('vm:entry-point')
Future<void> backgroundMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runBackground();
}
