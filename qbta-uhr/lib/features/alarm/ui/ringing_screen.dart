import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/platform_bridge.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../../ui/widgets/periodic_builder.dart';

/// Vollbild-Weckbildschirm, identisch auf allen Plattformen.
///
/// Bedienung wie bei der Google-Uhr: den runden Knopf nach links ziehen zum
/// Schlummern, nach rechts zum Beenden. Zusätzlich normale Schaltflächen
/// (Barrierefreiheit, Maus).
class RingingScreen extends ConsumerWidget {
  const RingingScreen({
    super.key,
    required this.item,
    required this.onDismiss,
    required this.onSnooze,
    required this.onAddMinute,
  });

  final ScheduleItem item;
  final VoidCallback onDismiss;
  final VoidCallback onSnooze;
  final VoidCallback onAddMinute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final isAlarm = item.key.kind == RingKind.alarm;
    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Tokens.s6),
          child: Column(
            children: [
              const Spacer(),
              Icon(isAlarm ? Icons.alarm : Icons.hourglass_bottom, size: 40, color: scheme.primary),
              const SizedBox(height: Tokens.s4),
              Text(
                item.title,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: Tokens.s4),
              PeriodicBuilder(
                period: const Duration(seconds: 1),
                builder: (context) {
                  final nowUtc = ref.read(wallClockProvider).nowUtc();
                  if (isAlarm) {
                    final now = tz.TZDateTime.from(nowUtc, ref.read(localZoneProvider));
                    final f = formatClock(context, now.hour, now.minute, settings.hourFormat);
                    return FittedBox(
                      child: Text(
                        f.period == null ? f.time : '${f.time} ${f.period}',
                        style: Tokens.clockDigits(96).copyWith(color: scheme.onSurface),
                      ),
                    );
                  }
                  final elapsed = nowUtc.difference(item.triggerAtUtc);
                  return FittedBox(
                    child: Text(formatCountdown(-elapsed), style: Tokens.clockDigits(96).copyWith(color: scheme.error)),
                  );
                },
              ),
              const Spacer(flex: 2),
              _SwipeControl(
                leftLabel: isAlarm ? l.snooze : l.plusOneMinute,
                rightLabel: isAlarm ? l.dismiss : l.stop,
                leftIcon: isAlarm ? Icons.snooze : Icons.more_time,
                rightIcon: isAlarm ? Icons.alarm_off : Icons.stop,
                onLeft: isAlarm ? onSnooze : onAddMinute,
                onRight: onDismiss,
                centerIcon: isAlarm ? Icons.alarm : Icons.hourglass_bottom,
              ),
              const SizedBox(height: Tokens.s8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                      onPressed: isAlarm ? onSnooze : onAddMinute,
                      icon: Icon(isAlarm ? Icons.snooze : Icons.more_time),
                      label: Text(isAlarm ? l.snooze : l.plusOneMinute),
                    ),
                  ),
                  const SizedBox(width: Tokens.s4),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                      onPressed: onDismiss,
                      icon: Icon(isAlarm ? Icons.alarm_off : Icons.stop),
                      label: Text(isAlarm ? l.dismiss : l.stop),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwipeControl extends StatefulWidget {
  const _SwipeControl({
    required this.leftLabel,
    required this.rightLabel,
    required this.leftIcon,
    required this.rightIcon,
    required this.onLeft,
    required this.onRight,
    required this.centerIcon,
  });

  final String leftLabel;
  final String rightLabel;
  final IconData leftIcon;
  final IconData rightIcon;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final IconData centerIcon;

  @override
  State<_SwipeControl> createState() => _SwipeControlState();
}

class _SwipeControlState extends State<_SwipeControl> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final max = (constraints.maxWidth / 2 - 48).clamp(40.0, 180.0);
        return ExcludeSemantics(
          child: SizedBox(
            width: double.infinity,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: constraints.maxWidth / 2 - max - 28,
                  child: Icon(
                    widget.leftIcon,
                    size: 32,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.6 + 0.4 * (-_dx / max).clamp(0, 1)),
                  ),
                ),
                Positioned(
                  right: constraints.maxWidth / 2 - max - 28,
                  child: Icon(
                    widget.rightIcon,
                    size: 32,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.6 + 0.4 * (_dx / max).clamp(0, 1)),
                  ),
                ),
                Transform.translate(
                  offset: Offset(_dx, 0),
                  child: GestureDetector(
                    onHorizontalDragUpdate: (d) => setState(() => _dx = (_dx + d.delta.dx).clamp(-max, max)),
                    onHorizontalDragEnd: (_) {
                      if (_dx >= max * 0.9) {
                        widget.onRight();
                      } else if (_dx <= -max * 0.9) {
                        widget.onLeft();
                      }
                      setState(() => _dx = 0);
                    },
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary),
                      child: Icon(widget.centerIcon, size: 40, color: scheme.onPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
