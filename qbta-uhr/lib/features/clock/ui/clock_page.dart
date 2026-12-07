import 'dart:async';
import '../../../core/platform/platform_compat.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/time/local_time_resolver.dart';
import '../../../core/time/time_zones.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../../ui/widgets/analog_clock.dart';
import '../../../ui/widgets/periodic_builder.dart';
import '../../alarm/domain/next_occurrence.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/world_clock.dart';

/// Maximale Breite von Listen im breiten Layout (Weltuhr, Runden).
const double wideListMaxWidth = 560;

/// Uhr-Tab: große Uhr und Weltuhr-Liste.
class ClockPage extends ConsumerWidget {
  const ClockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(worldClocksProvider).value ?? const <WorldClockEntry>[];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = windowClassOf(constraints.maxWidth) == WindowClass.expanded;
        // Ohne Städte steht die Uhr auf dem Desktop (und in breiten Fenstern)
        // mittig im ganzen Fenster.
        if (entries.isEmpty && (wide || isLinuxOrWindowsPlatform)) {
          return const _ScaledMainClock();
        }
        final list = _WorldClockList(entries: entries, shrinkWrap: !wide);
        if (wide) {
          return Row(
            children: [
              const Expanded(child: _ScaledMainClock()),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: wideListMaxWidth),
                    child: list,
                  ),
                ),
              ),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 140),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Tokens.s6),
              child: MainClock(),
            ),
            list,
          ],
        );
      },
    );
  }
}

/// Hauptuhr, die mit dem verfügbaren Platz wächst, mittig ausgerichtet.
class _ScaledMainClock extends StatelessWidget {
  const _ScaledMainClock();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      // Platz für Datum und nächsten Wecker unter der Uhr lassen.
      final analog = math.min(c.maxWidth * 0.75, c.maxHeight - 140).clamp(200.0, 560.0);
      final digital = math.min(c.maxWidth / 4.4, 200.0).clamp(64.0, 200.0);
      return Center(
        child: SingleChildScrollView(
          child: MainClock(analogSize: analog, digitalSize: digital),
        ),
      );
    },
  );
}

/// Große Hauptuhr (digital oder analog) mit Datum und nächstem Wecker.
class MainClock extends ConsumerWidget {
  const MainClock({super.key, this.analogSize = 240, this.digitalSize = 88});

  final double analogSize;
  final double digitalSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final loc = ref.watch(localZoneProvider);
    final analog = settings.clockStyle == ClockStyle.analog;
    return PeriodicBuilder(
      period: settings.showSeconds || analog ? const Duration(seconds: 1) : const Duration(minutes: 1),
      builder: (context) {
        final now = tz.TZDateTime.from(ref.read(wallClockProvider).nowUtc(), loc);
        final l = AppLocalizations.of(context);
        final text = Theme.of(context).textTheme;
        final scheme = Theme.of(context).colorScheme;
        final date = DateFormat.MMMMEEEEd(Localizations.localeOf(context).toLanguageTag()).format(now);
        final clock = analog
            ? ConstrainedBox(
                constraints: BoxConstraints.tightFor(width: analogSize, height: analogSize),
                child: AnalogClock(
                  hour: now.hour,
                  minute: now.minute,
                  second: now.second.toDouble(),
                  showSeconds: settings.showSeconds,
                ),
              )
            : _DigitalClock(now: now, settings: settings, size: digitalSize);
        return Semantics(
          liveRegion: false,
          label: '${formatClockString(context, now.hour, now.minute, settings.hourFormat)}, $date',
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              clock,
              const SizedBox(height: Tokens.s3),
              Text(date, style: text.titleMedium?.copyWith(color: scheme.onSurfaceVariant)),
              _NextAlarmLine(l: l, now: now.toUtc(), loc: loc),
              _HomeClock(now: now.toUtc(), loc: loc),
            ],
          ),
        );
      },
    );
  }
}

class _DigitalClock extends StatelessWidget {
  const _DigitalClock({required this.now, required this.settings, required this.size});

  final DateTime now;
  final AppSettings settings;
  final double size;

  @override
  Widget build(BuildContext context) {
    final f = formatClock(
      context,
      now.hour,
      now.minute,
      settings.hourFormat,
      second: settings.showSeconds ? now.second : null,
    );
    final scheme = Theme.of(context).colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s4),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: f.time,
                style: Tokens.clockDigits(size).copyWith(color: scheme.onSurface),
              ),
              if (f.period != null)
                TextSpan(
                  text: ' ${f.period}',
                  style: Tokens.clockDigits(size * 0.3, weight: 400).copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextAlarmLine extends ConsumerWidget {
  const _NextAlarmLine({required this.l, required this.now, required this.loc});

  final AppLocalizations l;
  final DateTime now;
  final tz.Location loc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(alarmsProvider).value ?? const [];
    DateTime? next;
    for (final a in alarms) {
      final t = NextOccurrence.after(a, now, loc);
      if (t != null && (next == null || t.isBefore(next))) next = t;
    }
    if (next == null) return const SizedBox.shrink();
    final settings = ref.watch(settingsProvider);
    final local = tz.TZDateTime.from(next, loc);
    final today = localDateOf(loc, now);
    final days = localDateOf(loc, next).difference(today).inDays;
    final time = formatClockString(context, local.hour, local.minute, settings.hourFormat);
    final day = days == 0 ? '' : (days == 1 ? '${l.tomorrow} ' : '${weekdayShort(context, local.weekday)} ');
    return Padding(
      padding: const EdgeInsets.only(top: Tokens.s1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alarm, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: Tokens.s1),
          Text(
            '$day$time',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Heimatzeit, wenn die aktuelle Zone davon abweicht (wie Google-Uhr).
class _HomeClock extends ConsumerWidget {
  const _HomeClock({required this.now, required this.loc});

  final DateTime now;
  final tz.Location loc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final homeName = settings.homeTimeZone;
    if (!settings.autoHomeClock || homeName == null || homeName == loc.name) return const SizedBox.shrink();
    tz.Location home;
    try {
      home = tz.getLocation(homeName);
    } catch (_) {
      return const SizedBox.shrink();
    }
    if (offsetAt(home, now) == offsetAt(loc, now)) return const SizedBox.shrink();
    final t = tz.TZDateTime.from(now, home);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Tokens.s2),
      child: Chip(
        avatar: const Icon(Icons.home_outlined, size: 18),
        label: Text('${l.homeTime}: ${formatClockString(context, t.hour, t.minute, settings.hourFormat)}'),
      ),
    );
  }
}

class _WorldClockList extends ConsumerWidget {
  const _WorldClockList({required this.entries, required this.shrinkWrap});

  final List<WorldClockEntry> entries;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    return PeriodicBuilder(
      period: const Duration(minutes: 1),
      builder: (context) => ReorderableListView.builder(
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
        padding: EdgeInsets.fromLTRB(Tokens.s4, shrinkWrap ? 0 : Tokens.s6, Tokens.s4, shrinkWrap ? 0 : 140),
        buildDefaultDragHandles: false,
        itemCount: entries.length,
        onReorderItem: (from, to) {
          final ids = entries.map((e) => e.id).toList();
          final id = ids.removeAt(from);
          ids.insert(to, id);
          unawaited(db.reorderWorldClocks(ids));
        },
        itemBuilder: (context, i) {
          final e = entries[i];
          final background = Container(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.s6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(Tokens.cardRadius),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Icon(Icons.delete_outline), Icon(Icons.delete_outline)],
            ),
          );
          return Padding(
            key: ValueKey('wc-${e.id}'),
            padding: const EdgeInsets.only(bottom: Tokens.s3),
            // Löschen: in beide Richtungen wischen oder antippen bzw.
            // Rechtsklick und „Entfernen“ wählen (auch ohne Wischgeste).
            child: Dismissible(
              key: ValueKey('wcd-${e.id}'),
              background: background,
              onDismissed: (_) => removeCityWithUndo(context, ref, entries, e),
              child: ReorderableDelayedDragStartListener(
                index: i,
                child: GestureDetector(
                  onTapUp: (d) => _menu(context, ref, e, d.globalPosition),
                  onSecondaryTapUp: (d) => _menu(context, ref, e, d.globalPosition),
                  child: WorldClockTile(entry: e),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _menu(BuildContext context, WidgetRef ref, WorldClockEntry e, Offset at) async {
    final l = AppLocalizations.of(context);
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final selected = await showMenu<bool>(
      context: context,
      position: RelativeRect.fromRect(at & Size.zero, Offset.zero & overlay.size),
      items: [
        PopupMenuItem(
          value: true,
          child: ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l.removeCity),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
    if (selected == true && context.mounted) removeCityWithUndo(context, ref, entries, e);
  }
}

/// Entfernt eine Stadt aus der Weltuhr und bietet „Rückgängig“ an (stellt sie
/// an derselben Position wieder her).
void removeCityWithUndo(BuildContext context, WidgetRef ref, List<WorldClockEntry> entries, WorldClockEntry e) {
  final l = AppLocalizations.of(context);
  final db = ref.read(dbProvider);
  final order = entries.map((x) => x.id).toList();
  unawaited(db.deleteWorldClock(e.id));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l.cityRemoved),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () async {
            final id = await db.addWorldClock(tzId: e.timeZone, cityId: e.cityId, name: e.cityName);
            await db.reorderWorldClocks([for (final x in order) x == e.id ? id : x]);
          },
        ),
      ),
    );
}

class WorldClockTile extends ConsumerWidget {
  const WorldClockTile({super.key, required this.entry});

  final WorldClockEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final local = ref.watch(localZoneProvider);
    final scheme = Theme.of(context).colorScheme;
    tz.Location zone;
    try {
      zone = tz.getLocation(entry.timeZone);
    } catch (_) {
      zone = tz.UTC;
    }
    final now = ref.read(wallClockProvider).nowUtc();
    final t = tz.TZDateTime.from(now, zone);
    final diff = offsetDifference(local, zone, now);
    final dayDiff = localDateOf(zone, now).difference(localDateOf(local, now)).inDays;
    final f = formatClock(context, t.hour, t.minute, settings.hourFormat);
    final day = dayDiff == 0 ? l.today : (dayDiff > 0 ? l.tomorrow : l.yesterday);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s6, vertical: Tokens.s5),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.cityName,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$day, ${formatOffsetDiff(l, diff)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: f.time,
                    style: Tokens.clockDigits(40, weight: 350).copyWith(color: scheme.onSurface),
                  ),
                  if (f.period != null) TextSpan(text: ' ${f.period}', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// „+6 Std.“, „−5:30 Std.“, „Gleiche Zeit“.
String formatOffsetDiff(AppLocalizations l, Duration d) {
  if (d == Duration.zero) return l.sameTime;
  final sign = d.isNegative ? '−' : '+';
  final minutes = d.inMinutes.abs();
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final value = m == 0 ? '$h' : '$h:${m.toString().padLeft(2, '0')}';
  return l.hoursOffset('$sign$value');
}
