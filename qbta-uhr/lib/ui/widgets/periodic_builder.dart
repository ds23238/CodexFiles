import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Baut genau an Sekunden- bzw. Minutengrenzen neu (AK-U1).
///
/// Kein Dauer-Ticker: Zwischen zwei Grenzen schläft die App. Unsichtbare
/// Seiten (TickerMode aus) aktualisieren sich gar nicht.
class PeriodicBuilder extends StatefulWidget {
  const PeriodicBuilder({super.key, required this.period, required this.builder});

  final Duration period;
  final WidgetBuilder builder;

  @override
  State<PeriodicBuilder> createState() => _PeriodicBuilderState();
}

class _PeriodicBuilderState extends State<PeriodicBuilder> {
  Timer? _timer;
  bool _enabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled != _enabled || _timer == null) {
      _enabled = enabled;
      _schedule();
    }
  }

  @override
  void didUpdateWidget(PeriodicBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    if (!_enabled) return;
    final now = DateTime.now();
    final periodUs = widget.period.inMicroseconds;
    final untilNext = periodUs - (now.microsecondsSinceEpoch % periodUs);
    // Kleiner Zuschlag, damit der Rebuild sicher nach der Grenze liegt.
    _timer = Timer(Duration(microseconds: untilNext + 2000), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// Baut bei jedem Frame neu, solange [active] und sichtbar (Stoppuhr mit
/// Hundertsteln, Timer-Ring). Sonst kein Ticker.
class FrameBuilder extends StatefulWidget {
  const FrameBuilder({super.key, required this.active, required this.builder});

  final bool active;
  final WidgetBuilder builder;

  @override
  State<FrameBuilder> createState() => _FrameBuilderState();
}

class _FrameBuilderState extends State<FrameBuilder> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(FrameBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && !_ticker.isActive) {
      unawaited(_ticker.start());
    } else if (!widget.active && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
