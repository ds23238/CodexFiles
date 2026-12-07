import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../../ui/widgets/periodic_builder.dart';
import '../../settings/ui/permissions.dart';
import '../domain/alarm.dart';
import '../domain/next_occurrence.dart';
import 'alarm_card.dart';

/// Wecker-Tab: Liste aufklappbarer Weckerkarten.
class AlarmPage extends ConsumerStatefulWidget {
  const AlarmPage({super.key});

  @override
  ConsumerState<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends ConsumerState<AlarmPage> {
  final Set<int> _expanded = {};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final alarms = ref.watch(alarmsProvider).value;
    if (alarms == null) return const SizedBox.shrink();
    if (alarms.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.alarm_off_outlined, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: Tokens.s4),
            Text(l.noAlarms, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );
    }
    Widget item(Alarm alarm) => Padding(
      padding: const EdgeInsets.only(bottom: Tokens.s3),
      child: Dismissible(
        key: ValueKey('alarm-${alarm.id}'),
        direction: DismissDirection.endToStart,
        background: _deleteBackground(context),
        onDismissed: (_) => deleteAlarmWithUndo(context, ref, alarm),
        child: AlarmCard(
          alarm: alarm,
          expanded: _expanded.contains(alarm.id),
          onToggleExpanded: () => setState(() {
            if (!_expanded.remove(alarm.id)) _expanded.add(alarm.id);
          }),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Breite Fenster: Karten in Spalten (je ≥ 420 px, höchstens drei),
        // zeilenweise verteilt, damit die Reihenfolge nach Uhrzeit erhalten bleibt.
        final columns = windowClassOf(constraints.maxWidth) == WindowClass.expanded
            ? (constraints.maxWidth / 420).floor().clamp(1, 3)
            : 1;
        return ListView(
          padding: const EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, Tokens.s4, 140),
          children: [
            _NextAlarmHeader(alarms: alarms),
            if (columns == 1)
              for (final alarm in alarms) item(alarm)
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: Tokens.s3),
                    Expanded(
                      child: Column(children: [for (var i = c; i < alarms.length; i += columns) item(alarms[i])]),
                    ),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _deleteBackground(BuildContext context) => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: Tokens.s6),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(Tokens.cardRadius),
    ),
    child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onErrorContainer),
  );
}

/// „Nächster Wecker in 7 Std. 12 Min.“
class _NextAlarmHeader extends ConsumerWidget {
  const _NextAlarmHeader({required this.alarms});

  final List<Alarm> alarms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loc = ref.watch(localZoneProvider);
    return PeriodicBuilder(
      period: const Duration(minutes: 1),
      builder: (context) {
        final now = ref.read(wallClockProvider).nowUtc();
        DateTime? next;
        for (final a in alarms) {
          final t = NextOccurrence.after(a, now, loc);
          if (t != null && (next == null || t.isBefore(next))) next = t;
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s2, Tokens.s2, Tokens.s2, Tokens.s4),
          child: Text(
            next == null ? l.noActiveAlarms : l.nextAlarmIn(formatRelative(l, next.difference(now))),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}

/// Löscht einen Wecker und bietet „Rückgängig“ an.
void deleteAlarmWithUndo(BuildContext context, WidgetRef ref, Alarm alarm) {
  final l = AppLocalizations.of(context);
  final coordinator = ref.read(coordinatorProvider);
  unawaited(coordinator.deleteAlarm(alarm.id));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l.alarmDeleted),
        action: SnackBarAction(label: l.undo, onPressed: () => unawaited(coordinator.saveAlarm(alarm.copyWith(id: 0)))),
      ),
    );
}

/// Zeigt die Zeitauswahl im eingestellten 12/24-h-Format.
Future<TimeOfDay?> pickTime(BuildContext context, WidgetRef ref, TimeOfDay initial) {
  final format = ref.read(settingsProvider).hourFormat;
  final h24 = use24h(context, format);
  return showTimePicker(
    context: context,
    initialTime: initial,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: h24),
      child: child!,
    ),
  );
}

/// FAB-Aktion: neuen Wecker anlegen.
Future<void> createAlarm(BuildContext context, WidgetRef ref) async {
  final now = TimeOfDay.now();
  final picked = await pickTime(context, ref, TimeOfDay(hour: (now.hour + 1) % 24, minute: 0));
  if (picked == null || !context.mounted) return;
  final settings = ref.read(settingsProvider);
  await ref
      .read(coordinatorProvider)
      .saveAlarm(
        Alarm(
          id: 0,
          hour: picked.hour,
          minute: picked.minute,
          gradualVolumeSeconds: settings.defaultGradualVolumeSeconds,
        ),
      );
  if (context.mounted) {
    final l = AppLocalizations.of(context);
    final loc = ref.read(localZoneProvider);
    final now = ref.read(wallClockProvider).nowUtc();
    final next = NextOccurrence.after(Alarm(id: 0, hour: picked.hour, minute: picked.minute), now, loc);
    if (next != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.alarmSetFor(formatRelative(l, next.difference(now))))));
    }
    await ensureAlarmPermissions(context, ref);
  }
}
