import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../../ui/widgets/periodic_builder.dart';
import '../../clock/ui/clock_page.dart' show wideListMaxWidth;
import '../domain/stopwatch_state.dart';

/// Stoppuhr-Tab.
class StopwatchPage extends ConsumerWidget {
  const StopwatchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stopwatchProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = windowClassOf(constraints.maxWidth) == WindowClass.expanded;
        final dial = Padding(
          padding: const EdgeInsets.all(Tokens.s6),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 440 : 340, maxHeight: wide ? 440 : 340),
            child: _StopwatchDial(state: state),
          ),
        );
        final controls = _Controls(state: state);
        final laps = _LapList(state: state);
        if (wide) {
          return Row(
            children: [
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [dial, controls]),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: wideListMaxWidth),
                    child: laps,
                  ),
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            Flexible(flex: 5, child: Center(child: dial)),
            if (state.laps.isNotEmpty) Flexible(flex: 4, child: laps),
            controls,
            const SizedBox(height: Tokens.s6),
          ],
        );
      },
    );
  }
}

class _StopwatchDial extends ConsumerWidget {
  const _StopwatchDial({required this.state});

  final StopwatchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final running = state.status == StopwatchStatus.running;
    return FrameBuilder(
      active: running,
      builder: (context) {
        final now = ref.read(sessionClockProvider).nowUtc();
        final elapsed = state.elapsedAt(now);
        final lapMarks = [for (final lap in state.laps) (lap.totalTime.inMilliseconds % 60000) / 60000];
        return AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: _DialPainter(
              fraction: (elapsed.inMilliseconds % 60000) / 60000,
              lapMarks: lapMarks,
              track: scheme.surfaceContainerHighest,
              dot: scheme.primary,
              mark: scheme.tertiary,
            ),
            child: Center(
              child: Semantics(
                label: formatStopwatch(elapsed),
                excludeSemantics: true,
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(Tokens.s8),
                    child: Text(
                      formatStopwatch(elapsed),
                      style: Tokens.clockDigits(64).copyWith(
                        color: state.status == StopwatchStatus.paused ? scheme.onSurfaceVariant : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.fraction,
    required this.lapMarks,
    required this.track,
    required this.dot,
    required this.mark,
  });

  final double fraction;
  final List<double> lapMarks;
  final Color track;
  final Color dot;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 8;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    Offset at(double f) => c + Offset(math.sin(f * 2 * math.pi), -math.cos(f * 2 * math.pi)) * r;
    for (final m in lapMarks.take(60)) {
      canvas.drawCircle(at(m), 3, Paint()..color = mark);
    }
    canvas.drawCircle(at(fraction), 8, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.fraction != fraction || old.lapMarks.length != lapMarks.length || old.dot != dot;
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.state});

  final StopwatchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.read(stopwatchProvider.notifier);
    final running = state.status == StopwatchStatus.running;
    final idle = state.status == StopwatchStatus.idle;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 72,
          child: idle
              ? null
              : IconButton.filledTonal(
                  iconSize: 28,
                  tooltip: l.reset,
                  onPressed: c.reset,
                  icon: const Icon(Icons.refresh),
                ),
        ),
        const SizedBox(width: Tokens.s6),
        FloatingActionButton.large(
          heroTag: 'stopwatch-fab',
          tooltip: running ? l.pause : l.start,
          onPressed: c.toggle,
          child: Icon(running ? Icons.pause : Icons.play_arrow, size: 40),
        ),
        const SizedBox(width: Tokens.s6),
        SizedBox(
          width: 72,
          child: running
              ? IconButton.filledTonal(
                  iconSize: 28,
                  tooltip: l.lap,
                  onPressed: c.lap,
                  icon: const Icon(Icons.timer_outlined),
                )
              : (state.laps.isNotEmpty || !idle)
              ? IconButton.filledTonal(
                  iconSize: 28,
                  tooltip: l.copyToClipboard,
                  onPressed: () => _copy(context, ref),
                  icon: const Icon(Icons.content_copy),
                )
              : null,
        ),
      ],
    );
  }

  /// Ergebnis in die Zwischenablage kopieren (kein Netzwerk, keine Freigabe
  /// an andere Apps ohne Zutun).
  Future<void> _copy(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final now = ref.read(sessionClockProvider).nowUtc();
    final b = StringBuffer('${l.stopwatch}: ${formatStopwatch(state.elapsedAt(now))}\n');
    for (final lap in state.laps.reversed) {
      b.writeln('${l.lapN(lap.index)}\t${formatStopwatch(lap.lapTime)}\t${formatStopwatch(lap.totalTime)}');
    }
    await Clipboard.setData(ClipboardData(text: b.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
    }
  }
}

class _LapList extends ConsumerWidget {
  const _LapList({required this.state});

  final StopwatchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final extremes = state.extremes;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(fontFeatures: Tokens.tabular);
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s8, vertical: Tokens.s2),
      itemCount: state.laps.length,
      itemExtent: 44,
      itemBuilder: (context, i) {
        final lap = state.laps[i];
        Color? color;
        String? tag;
        if (extremes != null && lap.index == extremes.fastest) {
          color = scheme.primary;
          tag = l.fastest;
        } else if (extremes != null && lap.index == extremes.slowest) {
          color = scheme.error;
          tag = l.slowest;
        }
        return Semantics(
          label: '${l.lapN(lap.index)}, ${formatStopwatch(lap.lapTime)}${tag == null ? '' : ', $tag'}',
          excludeSemantics: true,
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text('# ${lap.index}', style: style?.copyWith(color: scheme.onSurfaceVariant)),
              ),
              Expanded(
                child: Text(formatStopwatch(lap.lapTime), style: style?.copyWith(color: color)),
              ),
              Text(formatStopwatch(lap.totalTime), style: style?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        );
      },
    );
  }
}
