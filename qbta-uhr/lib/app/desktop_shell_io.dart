import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/platform/platform_bridge.dart';

/// Desktop-Integration für Linux und Windows (docs/PLAN.md, Abschnitt 10):
/// Fenster, Tray-Symbol, Autostart und Einzelinstanz.
class DesktopShell with WindowListener, TrayListener {
  DesktopShell({required this.closeToTray, required this.onQuit});

  /// Startparameter für den Autostart: ohne Fenster, nur Tray.
  static const String backgroundArg = '--background';

  final bool Function() closeToTray;

  /// Wird vor dem Beenden aufgerufen (z. B. Warnung bei aktiven Weckern).
  final Future<bool> Function() onQuit;

  Map<String, String> _strings = const {};
  bool _trayAvailable = false;

  // ---------------------------------------------------------- Einzelinstanz

  static RandomAccessFile? _lock;
  static StreamSubscription<FileSystemEvent>? _requestWatch;
  static Timer? _requestPoll;
  static const _showRequest = 'show';
  static const _replaceRequest = 'replace';

  /// Sichert ab, dass nur eine Instanz läuft. Eine zweite Instanz desselben
  /// Programms bittet die erste, ihr Fenster zu zeigen, und liefert `false`
  /// (dann beenden). Stammt die zweite Instanz aus einer anderen Programmdatei
  /// (z. B. ein neueres AppImage), beendet sich die laufende und die neue
  /// übernimmt – sonst würde nach einem Update weiter die alte Version laufen.
  ///
  /// Umsetzung über eine Sperrdatei im privaten Datenverzeichnis – ohne
  /// Sockets, also ohne jeden Netzwerkstapel.
  static Future<bool> ensureSingleInstance(
    String dataDirPath, {
    required void Function() onShowRequest,
    required void Function() onReplaceRequest,
  }) async {
    String path(String name) => '$dataDirPath${Platform.pathSeparator}$name';
    final lockFile = File(path('instance.lock'));
    final request = File(path('instance.request'));
    final owner = File(path('instance.owner'));
    final me = instanceIdentity(Platform.environment, Platform.resolvedExecutable);

    // Atomar schreiben (umbenennen), damit die laufende Instanz nie eine
    // halb geschriebene, leere Anfrage liest.
    Future<void> send(String kind) async {
      final tmp = File(path('instance.request.tmp'));
      await tmp.writeAsString(kind, flush: true);
      await tmp.rename(request.path);
    }

    Future<bool> tryLock() async {
      RandomAccessFile? raf;
      try {
        raf = await lockFile.open(mode: FileMode.write);
        await raf.lock(FileLock.exclusive);
        _lock = raf;
        return true;
      } on FileSystemException {
        await raf?.close();
        return false;
      }
    }

    if (!await tryLock()) {
      final running = owner.existsSync() ? owner.readAsStringSync() : '';
      if (running == me) {
        await send(_showRequest);
        return false;
      }
      // Andere Programmdatei: laufende Instanz ablösen und auf die Sperre warten.
      await send(_replaceRequest);
      final deadline = DateTime.now().add(const Duration(seconds: 15));
      var locked = false;
      while (!locked && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        locked = await tryLock();
      }
      if (!locked) return false;
    }
    if (request.existsSync()) request.deleteSync();
    owner.writeAsStringSync(me);

    void consume() {
      if (request.existsSync()) {
        String content;
        try {
          content = request.readAsStringSync();
          request.deleteSync();
        } on FileSystemException {
          return;
        }
        content == _replaceRequest ? onReplaceRequest() : onShowRequest();
      }
    }

    try {
      _requestWatch = Directory(dataDirPath).watch().listen((e) {
        if (e.path.endsWith('instance.request') || e is FileSystemMoveEvent) consume();
      });
    } on FileSystemException {
      _requestPoll = Timer.periodic(const Duration(seconds: 1), (_) => consume());
    }
    return true;
  }

  // -------------------------------------------------------------- Fenster

  static Future<void> initWindow({required bool hidden, required String title}) async {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(420, 760),
      minimumSize: Size(360, 600),
      center: true,
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: false,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setTitle(title);
      await windowManager.setPreventClose(true);
      if (!hidden) await _showFirstTime();
    });
  }

  static bool _shownOnce = false;

  /// Beim ersten Anzeigen maximiert öffnen (420 × 760 bleibt die Größe beim
  /// Wiederherstellen). Bei Start im Hintergrund erst, wenn das Fenster
  /// tatsächlich geöffnet wird – maximize() würde es unter Windows sofort zeigen.
  static Future<void> _showFirstTime() async {
    _shownOnce = true;
    await windowManager.show();
    await windowManager.maximize();
    await windowManager.focus();
  }

  Future<void> start() async {
    windowManager.addListener(this);
    trayManager.addListener(this);
  }

  Future<void> showWindow() async {
    if (!_shownOnce) return _showFirstTime();
    await windowManager.show();
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.focus();
  }

  /// Weckbildschirm: Fenster nach vorne holen, auch über anderen Fenstern.
  Future<void> bringToFrontForRinging() async {
    await showWindow();
    await windowManager.setAlwaysOnTop(true);
    unawaited(Future<void>.delayed(const Duration(seconds: 3), () => windowManager.setAlwaysOnTop(false)));
  }

  @override
  void onWindowClose() => unawaited(_handleClose());

  Future<void> _handleClose() async {
    if (closeToTray() && _trayAvailable) {
      await windowManager.hide();
    } else {
      await quit();
    }
  }

  /// Beendet die App. [replaced]: eine neuere Programmdatei übernimmt – ohne
  /// Rückfrage; Wecker und Timer stehen in der Datenbank und werden von der
  /// neuen Instanz wieder geplant.
  Future<void> quit({bool replaced = false}) async {
    if (!replaced && !await onQuit()) return;
    await trayManager.destroy();
    await _requestWatch?.cancel();
    _requestPoll?.cancel();
    await _lock?.unlock();
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
    exit(0);
  }

  // ----------------------------------------------------------------- Tray

  Future<void> initTray(Map<String, String> strings) async {
    _strings = strings;
    try {
      await trayManager.setIcon(Platform.isWindows ? 'assets/icons/tray.ico' : 'assets/icons/tray.png');
      await _setMenu();
      _trayAvailable = true;
    } catch (_) {
      // Kein Tray verfügbar (z. B. GNOME ohne AppIndicator-Erweiterung):
      // Schließen beendet dann die App bzw. minimiert stattdessen.
      _trayAvailable = false;
    }
  }

  Future<void> _setMenu() => trayManager.setContextMenu(
    Menu(
      items: [
        MenuItem(key: 'open', label: _strings['trayOpen'] ?? 'Open'),
        MenuItem.separator(),
        MenuItem(key: 'quit', label: _strings['trayQuit'] ?? 'Quit'),
      ],
    ),
  );

  Future<void> updateStrings(Map<String, String> strings) async {
    _strings = strings;
    if (_trayAvailable) await _setMenu();
  }

  /// Tooltip mit laufenden Timern bzw. Stoppuhr.
  Future<void> updateTooltip(OngoingState state, String Function(OngoingState) describe) async {
    if (!_trayAvailable || Platform.isLinux) return; // AppIndicator kennt keine Tooltips
    await trayManager.setToolTip(describe(state));
  }

  @override
  void onTrayIconMouseDown() => unawaited(showWindow());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'open':
        unawaited(showWindow());
      case 'quit':
        unawaited(quit());
    }
  }

  /// Beendet den Prozess (nur Desktop; im Web ohne Wirkung).
  static Never exitProcess() => exit(0);

  // ------------------------------------------------- Benachrichtigungen

  /// Initialisiert den Benachrichtigungsdienst des Desktops.
  static Future<void> setupNotifications() async {
    await localNotifier.setup(appName: 'QBTA Uhr', shortcutPolicy: ShortcutPolicy.requireCreate);
  }

  // ------------------------------------------------------------- Vollbild

  /// Vollbild umschalten (Nachtmodus). Im Web ohne Wirkung.
  static Future<void> setFullScreen(bool enabled) => windowManager.setFullScreen(enabled);

  // ------------------------------------------------------------- Autostart

  static Future<void> setLaunchAtStartup(bool enabled) async {
    if (!(Platform.isLinux || Platform.isWindows)) return;
    // In Flatpak verwaltet das Hintergrund-Portal den Autostart.
    if (Platform.environment.containsKey('FLATPAK_ID')) return;
    launchAtStartup.setup(
      appName: 'QBTA Uhr',
      appPath: autostartExecutable(Platform.environment, Platform.resolvedExecutable),
      args: const [backgroundArg],
    );
    if (enabled) {
      await launchAtStartup.enable();
    } else {
      await launchAtStartup.disable();
    }
  }
}

/// Programmpfad für den Autostart. Ein AppImage läuft aus einem bei jedem
/// Start neuen Mount-Verzeichnis; dauerhaft gültig ist nur der Pfad der
/// AppImage-Datei selbst (`$APPIMAGE`).
String autostartExecutable(Map<String, String> env, String resolvedExecutable) {
  final appImage = env['APPIMAGE'];
  return appImage != null && appImage.isNotEmpty ? appImage : resolvedExecutable;
}

/// Kennung der laufenden Programmdatei: Pfad, Änderungszeit und Größe. Ein
/// ersetztes AppImage am selben Pfad gilt damit ebenfalls als andere Datei.
String instanceIdentity(
  Map<String, String> env,
  String resolvedExecutable, {
  FileStat Function(String path) stat = FileStat.statSync,
}) {
  final path = autostartExecutable(env, resolvedExecutable);
  final s = stat(path);
  return '$path|${s.modified.millisecondsSinceEpoch}|${s.size}';
}

/// Eigene Titelleiste: auf GNOME, KDE, Windows 10 und 11 identisch.
class DesktopTitleBar extends StatelessWidget {
  const DesktopTitleBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              child: DragToMoveArea(
                child: SizedBox.expand(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
                    ),
                  ),
                ),
              ),
            ),
            _WindowButton(
              icon: Icons.remove,
              tooltip: AppLocalizations.of(context).windowMinimize,
              onPressed: windowManager.minimize,
            ),
            _WindowButton(
              icon: Icons.crop_square,
              tooltip: AppLocalizations.of(context).windowMaximize,
              onPressed: () async {
                if (await windowManager.isMaximized()) {
                  await windowManager.unmaximize();
                } else {
                  await windowManager.maximize();
                }
              },
            ),
            _WindowButton(
              icon: Icons.close,
              tooltip: AppLocalizations.of(context).windowClose,
              onPressed: windowManager.close,
              isClose: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowButton extends StatelessWidget {
  const _WindowButton({required this.icon, required this.tooltip, required this.onPressed, this.isClose = false});

  final IconData icon;
  final String tooltip;
  final Future<void> Function() onPressed;
  final bool isClose;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 46,
    height: 40,
    // Kein Tooltip: Die Titelleiste liegt außerhalb des Navigators und hat
    // daher kein Overlay. Die Beschriftung gibt es für Screenreader.
    child: IconButton(
      iconSize: 18,
      style: IconButton.styleFrom(
        shape: const RoundedRectangleBorder(),
        hoverColor: isClose ? Colors.red.withValues(alpha: 0.85) : null,
      ),
      onPressed: () => unawaited(onPressed()),
      icon: Icon(icon, semanticLabel: tooltip),
    ),
  );
}
