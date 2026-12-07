import 'dart:async';
import '../core/platform/platform_compat.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../features/alarm/ui/alarm_page.dart';
import '../features/clock/ui/city_search_page.dart';
import '../features/clock/ui/clock_page.dart';
import '../features/clock/ui/night_clock_page.dart';
import '../features/settings/ui/settings_page.dart';
import '../features/stopwatch/domain/stopwatch_state.dart';
import '../features/stopwatch/ui/stopwatch_page.dart';
import '../features/timer/domain/countdown_timer.dart';
import '../features/timer/ui/timer_page.dart';
import '../ui/theme/tokens.dart';
import 'providers.dart';

/// Hauptnavigation: Wecker · Uhr · Timer · Stoppuhr.
///
/// Compact: Navigationsleiste unten, FAB unten mittig.
/// Medium/Expanded: Navigation Rail links, FAB in der Rail.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const int alarmTab = 0;
  static const int clockTab = 1;
  static const int timerTab = 2;
  static const int stopwatchTab = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final index = ref.watch(tabProvider);
    final select = ref.read(tabProvider.notifier).select;
    final destinations = [
      (Icons.alarm_outlined, Icons.alarm, l.tabAlarm),
      (Icons.schedule_outlined, Icons.schedule, l.tabClock),
      (Icons.hourglass_empty, Icons.hourglass_bottom, l.tabTimer),
      (Icons.timer_outlined, Icons.timer, l.tabStopwatch),
    ];
    final titles = [l.tabAlarm, l.tabClock, l.tabTimer, l.tabStopwatch];

    final pages = IndexedStack(
      index: index,
      children: [
        for (var i = 0; i < 4; i++)
          TickerMode(
            enabled: i == index,
            child: switch (i) {
              alarmTab => const AlarmPage(),
              clockTab => const ClockPage(),
              timerTab => const TimerPage(),
              _ => const StopwatchPage(),
            },
          ),
      ],
    );

    final appBar = AppBar(
      title: Text(titles[index]),
      centerTitle: false,
      actions: [_Menu(index: index)],
    );

    return CallbackShortcuts(
      bindings: {
        for (var i = 0; i < 4; i++)
          SingleActivator(LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i), control: true): () => select(i),
        const SingleActivator(LogicalKeyboardKey.comma, control: true): () => openSettings(context),
        if (index == stopwatchTab) ...{
          const SingleActivator(LogicalKeyboardKey.space): () => ref.read(stopwatchProvider.notifier).toggle(),
          const SingleActivator(LogicalKeyboardKey.keyL): () {
            if (ref.read(stopwatchProvider).status == StopwatchStatus.running) {
              ref.read(stopwatchProvider.notifier).lap();
            }
          },
          const SingleActivator(LogicalKeyboardKey.keyR): () {
            if (ref.read(stopwatchProvider).status != StopwatchStatus.running) {
              ref.read(stopwatchProvider.notifier).reset();
            }
          },
        },
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cls = windowClassOf(constraints.maxWidth);
            if (cls == WindowClass.compact) {
              return Scaffold(
                appBar: appBar,
                body: pages,
                floatingActionButton: _fabFor(context, ref, index, large: true),
                floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
                bottomNavigationBar: NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: select,
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: d.$3),
                  ],
                ),
              );
            }
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: index,
                    onDestinationSelected: select,
                    groupAlignment: -0.6,
                    leading: Padding(
                      padding: const EdgeInsets.only(top: Tokens.s2, bottom: Tokens.s6),
                      child: _fabFor(context, ref, index, large: false) ?? const SizedBox(height: 56),
                    ),
                    destinations: [
                      for (final d in destinations)
                        NavigationRailDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3)),
                    ],
                  ),
                  Expanded(
                    child: Scaffold(
                      appBar: appBar,
                      body: cls == WindowClass.medium
                          ? Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: Tokens.maxContentWidth),
                                child: pages,
                              ),
                            )
                          : pages,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// FAB des Tabs: groß unten mittig (Compact) bzw. normal in der Rail.
  Widget? _fabFor(BuildContext context, WidgetRef ref, int index, {required bool large}) {
    final l = AppLocalizations.of(context);
    final (String tag, String tooltip, IconData icon, VoidCallback action) = switch (index) {
      alarmTab => ('fab-alarm', l.addAlarm, Icons.add, () => createAlarm(context, ref)),
      clockTab => (
        'fab-clock',
        l.addCity,
        Icons.public,
        () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CitySearchPage())),
      ),
      timerTab when _timerAddVisible(ref) => (
        'fab-timer',
        l.addTimer,
        Icons.add,
        () => ref.read(timerAddingProvider.notifier).set(true),
      ),
      _ => ('', '', Icons.add, () {}),
    };
    if (tag.isEmpty) return null;
    return large
        ? FloatingActionButton.large(heroTag: tag, tooltip: tooltip, onPressed: action, child: Icon(icon, size: 36))
        : FloatingActionButton(heroTag: tag, tooltip: tooltip, onPressed: action, child: Icon(icon));
  }
}

/// „+“ im Timer-Tab nur, wenn Timer existieren und kein Ziffernblock offen ist.
bool _timerAddVisible(WidgetRef ref) {
  final timers = ref.watch(timersProvider).value ?? const [];
  return timers.isNotEmpty && timers.length < CountdownTimer.maxConcurrent && !ref.watch(timerAddingProvider);
}

void openSettings(BuildContext context) =>
    unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())));

class _Menu extends StatelessWidget {
  const _Menu({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      tooltip: l.moreOptions,
      onSelected: (v) {
        switch (v) {
          case 'settings':
            openSettings(context);
          case 'night':
            unawaited(
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const NightClockPage(), fullscreenDialog: true)),
            );
          case 'privacy':
            unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyPage())));
        }
      },
      itemBuilder: (context) => [
        if (index == HomeShell.clockTab || isLinuxOrWindowsPlatform)
          PopupMenuItem(value: 'night', child: Text(l.nightMode)),
        PopupMenuItem(value: 'settings', child: Text(l.settings)),
        PopupMenuItem(value: 'privacy', child: Text(l.privacy)),
      ],
    );
  }
}
