import 'dart:async';
import '../core/platform/platform_compat.dart';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/platform/platform_bridge.dart';
import '../core/time/time_zones.dart';
import '../features/alarm/ui/ringing_screen.dart';
import '../features/settings/domain/app_settings.dart';
import '../ui/theme/app_theme.dart';
import 'bootstrap.dart';
import 'desktop_shell.dart';
import 'home_shell.dart';
import 'providers.dart';

/// Wurzel-Widget der App.
class QbtaApp extends ConsumerWidget {
  const QbtaApp({super.key, this.shell, this.home = const HomeShell()});

  final DesktopShell? shell;
  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final accent = ref.watch(systemAccentProvider).value;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: buildTheme(schemeFor(settings.colorScheme, Brightness.light, systemAccent: accent)),
      darkTheme: buildTheme(schemeFor(settings.colorScheme, Brightness.dark, systemAccent: accent)),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      scrollBehavior: const AppScrollBehavior(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => _AppFrame(shell: shell, child: child!),
      home: home,
    );
  }
}

/// Rahmen um alle Seiten: Desktop-Titelleiste, Weckbildschirm-Overlay,
/// Lebenszyklus und Übergabe lokalisierter Texte an die Plattform.
class _AppFrame extends ConsumerStatefulWidget {
  const _AppFrame({required this.shell, required this.child});

  final DesktopShell? shell;
  final Widget child;

  @override
  ConsumerState<_AppFrame> createState() => _AppFrameState();
}

class _AppFrameState extends ConsumerState<_AppFrame> {
  AppLifecycleListener? _lifecycle;
  StreamSubscription<void>? _systemSub;
  StreamSubscription<PlatformEvent>? _eventSub;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    final coordinator = ref.read(coordinatorProvider);
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) => unawaited(coordinator.setForeground(state == AppLifecycleState.resumed)),
      onResume: () => unawaited(_onSystemChange(processPending: true)),
    );
    _systemSub = ref.read(bridgeProvider).systemChanges.listen((_) => unawaited(_onSystemChange()));
    _eventSub = ref.read(bridgeProvider).events.listen((e) {
      if (e.type == PlatformEventType.openTab) ref.read(tabProvider.notifier).select(e.id);
    });
  }

  Future<void> _onSystemChange({bool processPending = false}) async {
    if (await refreshLocalTimeZone()) {
      ref.read(localZoneProvider.notifier).set(currentZone());
    }
    final coordinator = ref.read(coordinatorProvider);
    if (processPending) {
      await coordinator.processPending();
    } else {
      await coordinator.reconcile();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale != _locale) {
      _locale = locale;
      final l = AppLocalizations.of(context);
      ref.read(coordinatorProvider).strings = coordinatorStrings(l);
      final strings = nativeStrings(l);
      unawaited(ref.read(bridgeProvider).setStrings(strings));
      unawaited(widget.shell?.updateStrings(strings.values));
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    unawaited(_systemSub?.cancel());
    unawaited(_eventSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bridge = ref.watch(bridgeProvider);
    final l = AppLocalizations.of(context);
    Widget content = Stack(
      children: [
        widget.child,
        ValueListenableBuilder<List<ScheduleItem>>(
          valueListenable: bridge.ringing,
          builder: (context, ringing, _) {
            if (ringing.isEmpty) return const SizedBox.shrink();
            final item = ringing.last;
            return Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (_) => RingingScreen(
                    key: ValueKey(item.key),
                    item: item,
                    onDismiss: () => unawaited(bridge.dismiss(item.key)),
                    onSnooze: () => unawaited(bridge.snooze(item.key)),
                    onAddMinute: () => unawaited(bridge.addMinute(item.key)),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
    if (isLinuxOrWindowsPlatform) {
      content = Column(
        children: [
          DesktopTitleBar(title: l.appName),
          Expanded(child: content),
        ],
      );
    }
    return content;
  }
}

/// Wischen und Blättern auch mit Maus und Touchpad (Flutter erlaubt Ziehen
/// standardmäßig nur per Touch und Stift) – damit lassen sich z. B. mehrere
/// Timer auf dem Desktop wie auf dem Handy durchblättern.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
