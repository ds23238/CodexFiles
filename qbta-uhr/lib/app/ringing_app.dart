import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/db/database.dart';
import '../core/l10n/gen/app_localizations.dart';
import '../core/platform/android/android_bridge.dart';
import '../core/platform/platform_bridge.dart';
import '../core/time/time_zones.dart';
import '../core/util/app_paths.dart';
import '../features/alarm/ui/ringing_screen.dart';
import '../features/settings/domain/app_settings.dart';
import '../ui/theme/app_theme.dart';
import 'providers.dart';

/// Android: Weckbildschirm in eigener Engine (`RingingActivity`).
///
/// Klingeln, Ton und Vibration laufen nativ im `RingingService`; diese
/// Oberfläche sendet nur „Beenden“, „Schlummern“ bzw. „+1:00“ zurück. So
/// sieht der Weckbildschirm aus wie auf dem Desktop, und der Wecker klingelt
/// trotzdem, falls die Engine einmal nicht startet.
Future<void> runRingingApp() async {
  await initLocalTimeZone();
  final item = await AndroidBridge.currentRinging();
  var settings = const AppSettings();
  try {
    final db = await AppDatabase.open(await appDataDirectoryPath());
    settings = await db.loadSettings();
    await db.close();
  } catch (_) {
    // Standardeinstellungen genügen für den Weckbildschirm.
  }
  final bridge = AndroidBridge();
  runApp(
    ProviderScope(
      overrides: [initialSettingsProvider.overrideWithValue(settings), bridgeProvider.overrideWithValue(bridge)],
      child: _RingingApp(item: item, settings: settings, bridge: bridge),
    ),
  );
}

class _RingingApp extends StatelessWidget {
  const _RingingApp({required this.item, required this.settings, required this.bridge});

  final ScheduleItem? item;
  final AppSettings settings;
  final PlatformBridge bridge;

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(schemeFor(settings.colorScheme, Brightness.light)),
      darkTheme: buildTheme(schemeFor(settings.colorScheme, Brightness.dark)),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: item == null
          ? const Scaffold()
          : RingingScreen(
              item: item,
              onDismiss: () => _finish(bridge.dismiss(item.key)),
              onSnooze: () => _finish(bridge.snooze(item.key)),
              onAddMinute: () => _finish(bridge.addMinute(item.key)),
            ),
    );
  }

  void _finish(Future<void> action) => unawaited(action.then((_) => SystemNavigator.pop()));
}
