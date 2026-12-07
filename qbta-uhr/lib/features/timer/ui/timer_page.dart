import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/platform/platform_bridge.dart';
import '../../../core/util/format.dart';
import '../../../ui/theme/tokens.dart';
import '../../../ui/widgets/periodic_builder.dart';
import '../../alarm/ui/alarm_card.dart' show editTextDialog;
import '../domain/countdown_timer.dart';

/// Ob gerade ein weiterer Timer eingestellt wird (Ziffernblock trotz
/// vorhandener Timer). Der „+“-FAB der Shell setzt diesen Zustand.
final timerAddingProvider = NotifierProvider<TimerAdding, bool>(TimerAdding.new);

class TimerAdding extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// Timer-Tab: Ziffernblock zum Einstellen, danach blätterbare Timer-Karten.
class TimerPage extends ConsumerStatefulWidget {
  const TimerPage({super.key});

  @override
  ConsumerState<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends ConsumerState<TimerPage> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _start(Duration d, {String label = ''}) async {
    if (d <= Duration.zero) return;
    final timers = ref.read(timersProvider).value ?? const [];
    if (timers.length >= CountdownTimer.maxConcurrent) return;
    final now = ref.read(sessionClockProvider).nowUtc();
    final timer = CountdownTimer(id: 0, duration: d, label: label, sortOrder: timers.length).start(now);
    await ref.read(coordinatorProvider).saveTimer(timer);
    if (!mounted) return;
    ref.read(timerAddingProvider.notifier).set(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pages.hasClients) {
        unawaited(_pages.animateToPage(timers.length, duration: Tokens.medium4, curve: Tokens.emphasized));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final timers = ref.watch(timersProvider).value;
    final adding = ref.watch(timerAddingProvider);
    if (timers == null) return const SizedBox.shrink();
    if (timers.isEmpty || adding) {
      return TimerKeypad(
        onStart: _start,
        onCancel: timers.isEmpty ? null : () => ref.read(timerAddingProvider.notifier).set(false),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => windowClassOf(constraints.maxWidth) == WindowClass.compact
          ? _pager(timers)
          : _tiles(timers, constraints.maxWidth),
    );
  }

  /// Breite Fenster (vor allem Desktop): alle Timer als Kacheln nebeneinander,
  /// mittig ausgerichtet; bei vielen Timern wird zeilenweise gescrollt.
  Widget _tiles(List<CountdownTimer> timers, double width) {
    const tileWidth = 400.0;
    const gap = Tokens.s4;
    final fit = ((width - 2 * gap + gap) / (tileWidth + gap)).floor().clamp(1, 4);
    final columns = math.min(fit, timers.length);
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: math.min(width, columns * (tileWidth + gap) + gap),
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(gap, Tokens.s2, gap, 128),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            mainAxisExtent: 470,
          ),
          itemCount: timers.length,
          itemBuilder: (context, i) => TimerCard(key: ValueKey('timer-${timers[i].id}'), timer: timers[i]),
        ),
      ),
    );
  }

  /// Schmale Fenster (Handy): eine Karte, senkrecht blätterbar.
  Widget _pager(List<CountdownTimer> timers) {
    final multiple = timers.length > 1;
    // Karte und Seitenpunkte gemeinsam zentriert, damit die Punkte direkt
    // neben der Karte stehen statt am Fensterrand.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              scrollDirection: Axis.vertical,
              itemCount: timers.length,
              // Mausrad: genau eine Karte weiter bzw. zurück. Der Listener sitzt
              // innerhalb der Seite und registriert sich damit vor dem Scrollable
              // der PageView beim pointerSignalResolver – so gewinnt das
              // seitenweise Blättern gegen das pixelweise Scrollen.
              itemBuilder: (context, i) => Listener(
                onPointerSignal: (e) {
                  if (e is! PointerScrollEvent) return;
                  GestureBinding.instance.pointerSignalResolver.register(e, (event) {
                    final delta = (event as PointerScrollEvent).scrollDelta.dy;
                    final page = i + (delta > 0 ? 1 : -1);
                    if (delta != 0 && page >= 0 && page < timers.length && _pages.hasClients) {
                      unawaited(_pages.animateToPage(page, duration: Tokens.medium4, curve: Tokens.emphasized));
                    }
                  });
                },
                child: Padding(
                  // Rechts Platz für die Seitenpunkte, unten für den „+“-FAB.
                  padding: EdgeInsets.fromLTRB(Tokens.s4, Tokens.s2, multiple ? Tokens.s8 : Tokens.s4, 128),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: TimerCard(timer: timers[i]),
                  ),
                ),
              ),
            ),
            if (multiple)
              Positioned(
                right: Tokens.s3,
                top: 0,
                bottom: 128,
                child: Center(
                  child: _PageDots(controller: _pages, count: timers.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.controller, required this.count});

  final PageController controller;
  final int count;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final page = controller.hasClients ? (controller.page ?? 0).round() : 0;
      final scheme = Theme.of(context).colorScheme;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            Semantics(
              button: true,
              selected: i == page,
              label: '${i + 1} / $count',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => controller.animateToPage(i, duration: Tokens.medium4, curve: Tokens.emphasized),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == page ? scheme.primary : scheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Ziffernblock wie bei der Google-Uhr: Ziffern laufen von rechts ein.
class TimerKeypad extends ConsumerStatefulWidget {
  const TimerKeypad({super.key, required this.onStart, this.onCancel});

  final Future<void> Function(Duration d, {String label}) onStart;
  final VoidCallback? onCancel;

  @override
  ConsumerState<TimerKeypad> createState() => _TimerKeypadState();
}

class _TimerKeypadState extends ConsumerState<TimerKeypad> {
  String _digits = '';
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
    _visible = visible;
  }

  Duration get _duration => digitsToDuration(_digits);

  void _type(String d) {
    if (_digits.isEmpty && (d == '0' || d == '00')) return;
    setState(() => _digits = (_digits + d).length > 6 ? _digits : _digits + d);
  }

  void _back() {
    if (_digits.isNotEmpty) setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final ch = e.character;
    if (ch != null && RegExp(r'^\d$').hasMatch(ch)) {
      _type(ch);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.backspace) {
      _back();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.enter && _digits.isNotEmpty) {
      unawaited(widget.onStart(_duration));
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final padded = _digits.padLeft(6, '0');
    final presets = ref.watch(timerPresetsProvider).value ?? const <TimerPreset>[];

    Widget part(String value, String unit, int index) {
      // Bereits eingegebene Stellen hervorheben.
      final active = _digits.length > (4 - index * 2);
      final color = active ? scheme.primary : scheme.onSurfaceVariant.withValues(alpha: 0.6);
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: value,
              style: Tokens.clockDigits(64).copyWith(color: color),
            ),
            TextSpan(
              text: unit,
              style: Tokens.clockDigits(24, weight: 400).copyWith(color: color),
            ),
          ],
        ),
      );
    }

    final keys = <Widget>[
      for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '00', '0'])
        _KeyButton(label: d, onTap: () => _type(d)),
      _KeyButton(
        icon: Icons.backspace_outlined,
        tooltip: l.delete,
        onTap: _back,
        onLongPress: () => setState(() => _digits = ''),
        tonal: true,
      ),
    ];

    // Feste Bereiche oben und unten, der Ziffernblock füllt den Rest. So
    // bleibt der Start-Knopf bei jeder Fenstergröße sichtbar.
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Tokens.s6, Tokens.s2, Tokens.s6, Tokens.s4),
            child: Column(
              children: [
                if (widget.onCancel != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(tooltip: l.cancel, onPressed: widget.onCancel, icon: const Icon(Icons.close)),
                  ),
                Semantics(
                  label: formatCountdown(_duration),
                  liveRegion: true,
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        part(padded.substring(0, 2), l.unitH, 0),
                        const SizedBox(width: Tokens.s3),
                        part(padded.substring(2, 4), l.unitM, 1),
                        const SizedBox(width: Tokens.s3),
                        part(padded.substring(4, 6), l.unitS, 2),
                      ],
                    ),
                  ),
                ),
                const Divider(height: Tokens.s6),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final p in presets)
                        Padding(
                          padding: const EdgeInsets.only(right: Tokens.s2),
                          child: InputChip(
                            label: Text('${p.label.isEmpty ? '' : '${p.label} · '}${formatCountdown(p.duration)}'),
                            onPressed: () => widget.onStart(p.duration, label: p.label),
                            onDeleted: () => ref.read(dbProvider).deleteTimerPreset(p.id),
                            deleteButtonTooltipMessage: l.delete,
                          ),
                        ),
                      if (_digits.isNotEmpty)
                        ActionChip(
                          avatar: const Icon(Icons.bookmark_add_outlined, size: 18),
                          label: Text(l.saveAsPreset),
                          onPressed: () async {
                            final label = await editTextDialog(context, l.presetName, '', 30);
                            if (label != null) await ref.read(dbProvider).addTimerPreset(label.trim(), _duration);
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Tokens.s3),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: Column(
                      children: [
                        for (var r = 0; r < 4; r++) ...[
                          if (r > 0) const SizedBox(height: Tokens.s3),
                          Expanded(
                            child: Row(
                              children: [
                                for (var c = 0; c < 3; c++) ...[
                                  if (c > 0) const SizedBox(width: Tokens.s3),
                                  Expanded(child: keys[r * 3 + c]),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Tokens.s4),
                SizedBox(
                  height: Tokens.largeFab,
                  child: AnimatedScale(
                    scale: _digits.isEmpty ? 0 : 1,
                    duration: Tokens.short,
                    child: FloatingActionButton.large(
                      heroTag: 'timer-start',
                      tooltip: l.start,
                      onPressed: _digits.isEmpty ? null : () => widget.onStart(_duration),
                      child: const Icon(Icons.play_arrow, size: 40),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// „130“ → 1 min 30 s; „9000“ → 90 min. Begrenzt auf 99:59:59.
Duration digitsToDuration(String digits) {
  final p = digits.padLeft(6, '0');
  final d = Duration(
    hours: int.parse(p.substring(0, 2)),
    minutes: int.parse(p.substring(2, 4)),
    seconds: int.parse(p.substring(4, 6)),
  );
  return d > CountdownTimer.maxDuration ? CountdownTimer.maxDuration : d;
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({this.label, this.icon, this.tooltip, required this.onTap, this.onLongPress, this.tonal = false});

  final String? label;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final child = Material(
      color: tonal ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Center(
          child: icon != null
              ? Icon(icon, color: scheme.onSecondaryContainer)
              : Text(label!, style: Tokens.clockDigits(32, weight: 400).copyWith(color: scheme.onSurface)),
        ),
      ),
    );
    return tooltip == null ? child : Tooltip(message: tooltip, child: child);
  }
}

/// Ein Timer als Karte (wie die frühere Google-Uhr): kontrastfarbige Fläche
/// mit runden Ecken, Label oben links, Schließen oben rechts, darunter der
/// Kreisfortschritt und die Bedienknöpfe.
class TimerCard extends ConsumerWidget {
  const TimerCard({super.key, required this.timer});

  final CountdownTimer timer;

  void _save(WidgetRef ref, CountdownTimer t) => unawaited(ref.read(coordinatorProvider).saveTimer(t));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final clock = ref.read(sessionClockProvider);
    final ringing = timer.status == TimerStatus.ringing;
    final running = timer.status == TimerStatus.running;
    final idle = timer.status == TimerStatus.idle;
    final key = RingKey(RingKind.timer, timer.id);
    final title = timer.label.isEmpty ? l.timerAutoLabel(shortDuration(l, timer.duration)) : timer.label;

    void primaryAction() {
      final now = clock.nowUtc();
      if (ringing) {
        unawaited(ref.read(bridgeProvider).dismiss(key));
        _save(ref, timer.reset());
      } else if (running) {
        _save(ref, timer.pause(now));
      } else {
        _save(ref, timer.start(now));
      }
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Card(
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.s6, Tokens.s4, Tokens.s4, Tokens.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Kopfzeile: Label (antippen zum Bearbeiten) und Schließen
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: '${l.label}: $title',
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final label = await editTextDialog(context, l.label, timer.label, 30);
                          if (label != null) _save(ref, timer.withLabel(label.trim()));
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: Tokens.s2),
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: l.delete,
                    style: IconButton.styleFrom(backgroundColor: scheme.surfaceContainerHighest),
                    onPressed: () => ref.read(coordinatorProvider).deleteTimer(timer.id),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: Tokens.s2),
              // Flexible: Bei niedrigen Fenstern schrumpft der Ring, statt dass
              // die Karte unten abgeschnitten wird.
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(right: Tokens.s2),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
                    child: FrameBuilder(
                      active: running || ringing,
                      builder: (context) {
                        final now = clock.nowUtc();
                        final left = timer.remainingAt(now);
                        return AspectRatio(
                          aspectRatio: 1,
                          child: CustomPaint(
                            painter: _RingPainter(
                              progress: timer.progressAt(now),
                              track: scheme.surfaceContainerHighest,
                              color: ringing ? scheme.error : scheme.primary,
                            ),
                            child: Center(
                              child: Semantics(
                                label: formatCountdown(left),
                                excludeSemantics: true,
                                child: FittedBox(
                                  child: Padding(
                                    padding: const EdgeInsets.all(Tokens.s8),
                                    child: Text(
                                      formatCountdown(left),
                                      style: Tokens.clockDigits(64, weight: 400).copyWith(
                                        color: timer.status == TimerStatus.paused
                                            ? scheme.onSurfaceVariant
                                            : (ringing ? scheme.error : scheme.onSurface),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Tokens.s5),
              // Bedienung: Zurücksetzen · Start/Pause/Stopp (Pille) · +1:00
              Padding(
                padding: const EdgeInsets.only(right: Tokens.s2),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: idle || ringing
                            ? null
                            : IconButton.filledTonal(
                                iconSize: 26,
                                tooltip: l.reset,
                                style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                                onPressed: () => _save(ref, timer.reset()),
                                icon: const Icon(Icons.refresh),
                              ),
                      ),
                    ),
                    Tooltip(
                      message: ringing ? l.stop : (running ? l.pause : l.start),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(128, 72),
                          shape: const StadiumBorder(),
                          backgroundColor: ringing ? scheme.errorContainer : scheme.primaryContainer,
                          foregroundColor: ringing ? scheme.onErrorContainer : scheme.onPrimaryContainer,
                        ),
                        onPressed: primaryAction,
                        child: Icon(ringing ? Icons.stop : (running ? Icons.pause : Icons.play_arrow), size: 32),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: idle
                            ? null
                            : TextButton(
                                onPressed: () {
                                  if (ringing) unawaited(ref.read(bridgeProvider).dismiss(key));
                                  _save(ref, timer.addMinute(clock.nowUtc()));
                                },
                                child: Text(
                                  l.plusOneMinute,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track, required this.color});

  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - 8);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, stroke..color = track);
    final sweep = (1 - progress) * 2 * math.pi;
    if (sweep > 0) canvas.drawArc(rect, -math.pi / 2, sweep, false, stroke..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}
