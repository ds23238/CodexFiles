import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/platform/platform_bridge.dart';

/// Desktop-Integration für Linux und Windows. Im Web stellt dieser Stub
/// alle Funktionen ohne Wirkung bereit, damit der gemeinsame Code kompiliert.
class DesktopShell {
  DesktopShell({required this.closeToTray, required this.onQuit});

  /// Startparameter für den Autostart: ohne Fenster, nur Tray.
  static const String backgroundArg = '--background';

  final bool Function() closeToTray;

  /// Wird vor dem Beenden aufgerufen (z. B. Warnung bei aktiven Weckern).
  final Future<bool> Function() onQuit;

  static Future<bool> ensureSingleInstance(
    String dataDirPath, {
    required void Function() onShowRequest,
    required void Function() onReplaceRequest,
  }) async => true;

  static Future<void> initWindow({required bool hidden, required String title}) async {}

  static Future<void> setupNotifications() async {}

  static Future<void> setFullScreen(bool enabled) async {}

  static Future<void> setLaunchAtStartup(bool enabled) async {}

  /// Beendet den Prozess (nur Desktop; im Web ohne Wirkung).
  static void exitProcess() {}

  Future<void> start() async {}

  Future<void> showWindow() async {}

  Future<void> bringToFrontForRinging() async {}

  Future<void> quit({bool replaced = false}) async {}

  Future<void> initTray(Map<String, String> strings) async {}

  Future<void> updateStrings(Map<String, String> strings) async {}

  Future<void> updateTooltip(OngoingState state, String Function(OngoingState) describe) async {}
}

/// Im Web gibt es keine eigene Fenstertitelleiste.
class DesktopTitleBar extends StatelessWidget {
  const DesktopTitleBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
