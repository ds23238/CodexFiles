import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/db/database.dart';
import '../core/l10n/gen/app_localizations.dart';
import '../core/platform/android/android_bridge.dart';
import '../core/platform/platform_bridge.dart';
import '../core/platform/platform_compat.dart';
import '../core/time/clock.dart';
import '../core/time/time_zones.dart';
import '../core/util/app_paths.dart';
import '../core/util/format.dart';
import '../features/settings/domain/app_settings.dart';
import 'coordinator.dart';

/// Gemeinsam genutzte Dienste einer Flutter-Engine.
class AppServices {
  AppServices({
    required this.db,
    required this.bridge,
    required this.coordinator,
    required this.wallClock,
    required this.sessionClock,
    required this.settings,
  });

  final AppDatabase db;
  final PlatformBridge bridge;
  final Coordinator coordinator;
  final Clock wallClock;
  final Clock sessionClock;
  final AppSettings settings;
}

/// Lokalisierung passend zur Systemsprache (ohne BuildContext).
AppLocalizations systemLocalizations() {
  final locales = PlatformDispatcher.instance.locales;
  for (final l in locales) {
    for (final s in AppLocalizations.supportedLocales) {
      if (s.languageCode == l.languageCode) return lookupAppLocalizations(s);
    }
  }
  return lookupAppLocalizations(const Locale('en'));
}

CoordinatorStrings coordinatorStrings(AppLocalizations l) => CoordinatorStrings(
  alarm: l.tabAlarm,
  timer: l.tabTimer,
  stopwatch: l.tabStopwatch,
  timerAuto: (d) => l.timerAutoLabel(shortDuration(l, d)),
);

/// Texte für native Benachrichtigungen, Tray und Desktop-Hinweise.
NativeStrings nativeStrings(AppLocalizations l) => NativeStrings({
  'appName': l.appName,
  'alarm': l.tabAlarm,
  'timer': l.tabTimer,
  'stopwatch': l.tabStopwatch,
  'snooze': l.snooze,
  'dismiss': l.dismiss,
  'stop': l.stop,
  'addMinute': l.plusOneMinute,
  'pause': l.pause,
  'resume': l.resume,
  'lap': l.lap,
  'reset': l.reset,
  'upcomingAlarm': l.upcomingAlarm,
  'dismissNow': l.dismissNow,
  'missedAlarm': l.missedAlarm,
  'timerExpired': l.timerExpired,
  'snoozedUntil': l.snoozedUntil('%s'),
  'at': '',
  'trayOpen': l.trayOpen,
  'trayQuit': l.trayQuit,
  'chAlarm': l.channelAlarm,
  'chUpcoming': l.channelUpcoming,
  'chMissed': l.channelMissed,
  'chTimerRunning': l.channelTimerRunning,
  'chTimerDone': l.channelTimerDone,
  'chStopwatch': l.channelStopwatch,
});

/// Lizenzen gebündelter Inhalte für die Lizenzseite.
void registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Google Sans Flex'], await rootBundle.loadString('assets/fonts/OFL.txt'));
    yield LicenseEntryWithLineBreaks(['GeoNames'], await rootBundle.loadString('assets/legal/GEONAMES.txt'));
    yield const LicenseEntryWithLineBreaks([
      'IANA Time Zone Database ($bundledTzdataVersion)',
    ], 'The tz database is in the public domain.');
  });
}

/// Initialisiert Zeitzonen, Datenbank, Plattformanbindung und Koordinator.
Future<AppServices> createServices({
  required PlatformBridge Function(AppSettings settings, Clock wallClock) bridgeFactory,
  bool foreground = true,
}) async {
  await initLocalTimeZone();
  final db = await AppDatabase.open(await appDataDirectoryPath());
  var settings = await db.loadSettings();
  if (settings.homeTimeZone == null) {
    // Erster Start: aktuelle Zone als Heimatzone merken.
    settings = settings.withValue('homeTimeZone', currentZoneName());
    await db.saveSettings(settings);
  }
  final wall = SystemClock();
  final session = SessionClock(wall);
  final bridge = bridgeFactory(settings, wall);
  final l = systemLocalizations();
  await bridge.setStrings(nativeStrings(l));
  final coordinator = Coordinator(
    db: db,
    bridge: bridge,
    wallClock: wall,
    sessionClock: session,
    location: currentZone,
    strings: coordinatorStrings(l),
    rescheduleRingingTimers: !isAndroidPlatform,
  );
  await coordinator.setForeground(foreground);
  return AppServices(
    db: db,
    bridge: bridge,
    coordinator: coordinator,
    wallClock: wall,
    sessionClock: session,
    settings: settings,
  );
}

/// Einstiegspunkt der Android-Hintergrund-Engine: verarbeitet Ereignisse aus
/// Benachrichtigungen bzw. nach Neustart/Zeitänderung und plant neu.
Future<void> runBackground() async {
  try {
    final services = await createServices(bridgeFactory: (_, _) => AndroidBridge(), foreground: false);
    await services.coordinator.processPending();
    await services.db.close();
  } catch (e, s) {
    debugPrint('Hintergrundverarbeitung fehlgeschlagen: $e\n$s');
  } finally {
    await AndroidBridge.backgroundDone();
  }
}
