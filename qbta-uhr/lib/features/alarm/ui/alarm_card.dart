import 'dart:async';
import '../../../core/platform/platform_compat.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/time/local_time_resolver.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/ui/sound_picker.dart';
import '../domain/alarm.dart';
import '../domain/next_occurrence.dart';
import 'alarm_page.dart';

/// Aufklappbare Weckerkarte im Stil der Google-Uhr.
class AlarmCard extends ConsumerWidget {
  const AlarmCard({super.key, required this.alarm, required this.expanded, required this.onToggleExpanded});

  final Alarm alarm;
  final bool expanded;
  final VoidCallback onToggleExpanded;

  void _save(WidgetRef ref, Alarm a) => unawaited(ref.read(coordinatorProvider).saveAlarm(a));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final active = alarm.enabled || alarm.snoozedUntil != null;
    final time = formatClock(context, alarm.hour, alarm.minute, settings.hourFormat);
    final timeColor = active ? scheme.onSurface : scheme.onSurfaceVariant.withValues(alpha: 0.7);

    return Card(
      color: expanded ? scheme.surfaceContainerHigh : scheme.surfaceContainer,
      child: InkWell(
        onTap: onToggleExpanded,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s5, Tokens.s4, Tokens.s3, Tokens.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      alarm.label.isEmpty ? (expanded ? '' : ' ') : alarm.label,
                      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: expanded ? l.collapse : l.expand,
                    onPressed: onToggleExpanded,
                    icon: AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: Tokens.short,
                      child: const Icon(Icons.expand_more),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Semantics(
                    button: true,
                    label: l.changeTime,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _changeTime(context, ref),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: time.time,
                              style: Tokens.clockDigits(56, weight: 400).copyWith(color: timeColor),
                            ),
                            if (time.period != null)
                              TextSpan(
                                text: ' ${time.period}',
                                style: text.titleLarge?.copyWith(color: timeColor),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: Tokens.s2, right: Tokens.s2),
                    child: Switch(value: alarm.enabled, onChanged: (on) => _setEnabled(context, ref, on)),
                  ),
                ],
              ),
              const SizedBox(height: Tokens.s1),
              _Summary(alarm: alarm),
              AnimatedSize(
                duration: Tokens.medium4,
                curve: Tokens.emphasized,
                alignment: Alignment.topCenter,
                child: expanded
                    ? _Details(alarm: alarm, save: (a) => _save(ref, a))
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _changeTime(BuildContext context, WidgetRef ref) async {
    final picked = await pickTime(context, ref, TimeOfDay(hour: alarm.hour, minute: alarm.minute));
    if (picked == null) return;
    _save(
      ref,
      alarm.copyWith(
        hour: picked.hour,
        minute: picked.minute,
        enabled: true,
        skipUntil: () => null,
        snoozedUntil: () => null,
      ),
    );
  }

  void _setEnabled(BuildContext context, WidgetRef ref, bool on) {
    var a = alarm.copyWith(enabled: on, snoozedUntil: () => null, skipUntil: () => null);
    if (on && a.oneShotDate != null) {
      // Abgelaufenes Datum beim Wiedereinschalten verwerfen.
      final next = NextOccurrence.after(a, ref.read(wallClockProvider).nowUtc(), ref.read(localZoneProvider));
      if (next == null) a = a.copyWith(oneShotDate: () => null);
    }
    _save(ref, a);
  }
}

/// Wiederholung bzw. nächstes Auftreten in einer Zeile.
class _Summary extends ConsumerWidget {
  const _Summary({required this.alarm});

  final Alarm alarm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final loc = ref.watch(localZoneProvider);
    final now = ref.read(wallClockProvider).nowUtc();
    final scheme = Theme.of(context).colorScheme;
    String text;
    if (alarm.snoozedUntil != null && alarm.snoozedUntil!.isAfter(now)) {
      final t = tz.TZDateTime.from(alarm.snoozedUntil!, loc);
      text = l.snoozedUntil(formatClockString(context, t.hour, t.minute, settings.hourFormat));
    } else {
      text = repeatSummary(context, l, alarm, settings, loc, now);
      if (alarm.isRepeating && alarm.enabled && alarm.skipUntil != null && alarm.skipUntil!.isAfter(now)) {
        text = '$text · ${l.nextSkipped}';
      }
    }
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: Tokens.s1),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
    );
  }
}

String repeatSummary(
  BuildContext context,
  AppLocalizations l,
  Alarm alarm,
  AppSettings settings,
  tz.Location loc,
  DateTime now,
) {
  if (alarm.isRepeating) {
    if (alarm.weekdays == Weekdays.all) return l.everyDay;
    if (alarm.weekdays == Weekdays.workdays) return l.workdays;
    if (alarm.weekdays == Weekdays.weekend) return l.weekends;
    final first = firstWeekdayFor(context, settings.firstWeekday);
    return [
      for (final d in orderedWeekdays(first))
        if (Weekdays.contains(alarm.weekdays, d)) weekdayShort(context, d),
    ].join(', ');
  }
  if (!alarm.enabled) return l.notScheduled;
  final next = NextOccurrence.after(alarm, now, loc);
  if (next == null) return l.notScheduled;
  final today = localDateOf(loc, now);
  final day = localDateOf(loc, next);
  final diff = day.difference(today).inDays;
  if (diff == 0) return l.today;
  if (diff == 1) return l.tomorrow;
  return weekdayLong(context, day.weekday);
}

class _Details extends ConsumerWidget {
  const _Details({required this.alarm, required this.save});

  final Alarm alarm;
  final void Function(Alarm) save;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final scheme = Theme.of(context).colorScheme;
    final first = firstWeekdayFor(context, settings.firstWeekday);
    final now = ref.read(wallClockProvider).nowUtc();
    final loc = ref.read(localZoneProvider);
    final skipped = alarm.skipUntil != null && alarm.skipUntil!.isAfter(now);

    return Padding(
      padding: const EdgeInsets.only(top: Tokens.s3, right: Tokens.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Wochentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final d in orderedWeekdays(first))
                _DayChip(
                  label: weekdayNarrow(context, d),
                  tooltip: weekdayLong(context, d),
                  selected: Weekdays.contains(alarm.weekdays, d),
                  onTap: () => save(
                    alarm.copyWith(
                      weekdays: Weekdays.toggle(alarm.weekdays, d),
                      oneShotDate: () => null,
                      skipUntil: () => null,
                      enabled: true,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Tokens.s3),
          _DetailTile(
            icon: Icons.label_outline,
            title: alarm.label.isEmpty ? l.addLabel : alarm.label,
            onTap: () => _editLabel(context),
          ),
          if (!alarm.isRepeating)
            _DetailTile(
              icon: Icons.event_outlined,
              title: alarm.oneShotDate == null
                  ? l.pickDate
                  : MaterialLocalizations.of(context).formatMediumDate(alarm.oneShotDate!),
              onTap: () => _pickDate(context),
              trailing: alarm.oneShotDate == null
                  ? null
                  : IconButton(
                      tooltip: l.clearDate,
                      icon: const Icon(Icons.close),
                      onPressed: () => save(alarm.copyWith(oneShotDate: () => null)),
                    ),
            ),
          _DetailTile(
            icon: Icons.notifications_active_outlined,
            title: soundLabel(l, alarm.soundId),
            onTap: () async {
              final id = await showSoundPicker(context, alarm.soundId);
              if (id != null) save(alarm.copyWith(soundId: id));
            },
          ),
          if (isAndroidPlatform)
            CheckboxListTile(
              contentPadding: const EdgeInsets.only(left: 4),
              secondary: const Icon(Icons.vibration),
              title: Text(l.vibrate),
              value: alarm.vibrate,
              onChanged: (v) => save(alarm.copyWith(vibrate: v ?? false)),
            ),
          _DetailTile(
            icon: Icons.trending_up,
            title: l.gradualVolume,
            subtitle: gradualLabel(l, alarm.gradualVolumeSeconds),
            onTap: () async {
              final v = await pickOption<int>(
                context,
                l.gradualVolume,
                AppSettings.gradualOptions,
                alarm.gradualVolumeSeconds,
                (v) => gradualLabel(l, v),
              );
              if (v != null) save(alarm.copyWith(gradualVolumeSeconds: v));
            },
          ),
          _DetailTile(
            icon: Icons.snooze,
            title: l.snoozeLength,
            subtitle: l.minutesN(alarm.snoozeMinutes ?? settings.snoozeMinutes),
            onTap: () async {
              final v = await pickOption<int>(
                context,
                l.snoozeLength,
                const [1, 2, 3, 4, 5, 10, 15, 20, 25, 30],
                alarm.snoozeMinutes ?? settings.snoozeMinutes,
                l.minutesN,
              );
              if (v != null) save(alarm.copyWith(snoozeMinutes: () => v));
            },
          ),
          if (alarm.isRepeating && alarm.enabled)
            _DetailTile(
              icon: skipped ? Icons.undo : Icons.skip_next_outlined,
              title: skipped ? l.undoSkip : l.skipNext,
              onTap: () {
                if (skipped) {
                  save(alarm.copyWith(skipUntil: () => null));
                } else {
                  final next = NextOccurrence.after(alarm.copyWith(skipUntil: () => null), now, loc);
                  if (next != null) save(alarm.copyWith(skipUntil: () => next));
                }
              },
            ),
          const SizedBox(height: Tokens.s2),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => deleteAlarmWithUndo(context, ref, alarm),
              icon: const Icon(Icons.delete_outline),
              label: Text(l.delete),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editLabel(BuildContext context) async {
    final label = await editTextDialog(context, AppLocalizations.of(context).label, alarm.label, Alarm.maxLabelLength);
    if (label != null) save(alarm.copyWith(label: label.trim()));
  }

  Future<void> _pickDate(BuildContext context) async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 366 * 2)),
      initialDate: alarm.oneShotDate?.toLocal() ?? today,
    );
    if (picked != null) {
      save(alarm.copyWith(oneShotDate: () => DateTime.utc(picked.year, picked.month, picked.day), enabled: true));
    }
  }
}

String gradualLabel(AppLocalizations l, int seconds) => switch (seconds) {
  0 => l.off,
  < 60 => l.secondsN(seconds),
  _ => l.minutesN(seconds ~/ 60),
};

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label, required this.tooltip, required this.selected, required this.onTap});

  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        selected: selected,
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          shape: CircleBorder(side: selected ? BorderSide.none : BorderSide(color: scheme.outlineVariant)),
          color: selected ? scheme.primary : Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: Tokens.chipSize,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.icon, required this.title, this.subtitle, required this.onTap, this.trailing});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.only(left: 4),
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: trailing,
    onTap: onTap,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );
}

/// Einfacher Auswahldialog.
Future<T?> pickOption<T>(BuildContext context, String title, List<T> options, T current, String Function(T) label) =>
    showDialog<T>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          RadioGroup<T>(
            groupValue: current,
            onChanged: (v) => Navigator.pop(context, v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [for (final o in options) RadioListTile<T>(value: o, title: Text(label(o)))],
            ),
          ),
        ],
      ),
    );

/// Texteingabedialog.
Future<String?> editTextDialog(BuildContext context, String title, String initial, int maxLength) => showDialog<String>(
  context: context,
  builder: (context) => _TextDialog(title: title, initial: initial, maxLength: maxLength),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, required this.initial, required this.maxLength});

  final String title;
  final String initial;
  final int maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: Text(l.ok)),
      ],
    );
  }
}
