import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Analoges Zifferblatt in Material-3-„Cookie“-Form (gewellter Rand).
class AnalogClock extends StatelessWidget {
  const AnalogClock({
    super.key,
    required this.hour,
    required this.minute,
    required this.second,
    this.showSeconds = true,
  });

  final int hour;
  final int minute;
  final double second;
  final bool showSeconds;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: AnalogClockPainter(
          hour: hour,
          minute: minute,
          second: second,
          showSeconds: showSeconds,
          face: scheme.surfaceContainerHighest,
          hourHand: scheme.primary,
          minuteHand: scheme.onSurface,
          secondHand: scheme.tertiary,
          ticks: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class AnalogClockPainter extends CustomPainter {
  AnalogClockPainter({
    required this.hour,
    required this.minute,
    required this.second,
    required this.showSeconds,
    required this.face,
    required this.hourHand,
    required this.minuteHand,
    required this.secondHand,
    required this.ticks,
  });

  final int hour;
  final int minute;
  final double second;
  final bool showSeconds;
  final Color face;
  final Color hourHand;
  final Color minuteHand;
  final Color secondHand;
  final Color ticks;

  static Path cookiePath(Offset c, double radius, {int waves = 12, double depth = 0.035}) {
    final path = Path();
    const steps = 360;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps * 2 * math.pi;
      final r = radius * (1 - depth + depth * math.cos(waves * t));
      final p = c + Offset(math.cos(t), math.sin(t)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawPath(cookiePath(c, r), Paint()..color = face);

    final tickPaint = Paint()..color = ticks;
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * 2 * math.pi;
      final p = c + Offset(math.sin(a), -math.cos(a)) * r * 0.80;
      canvas.drawCircle(p, r * (i % 3 == 0 ? 0.022 : 0.012), tickPaint);
    }

    void hand(double turns, double length, double width, Color color) {
      final a = turns * 2 * math.pi;
      final end = c + Offset(math.sin(a), -math.cos(a)) * r * length;
      canvas.drawLine(
        c,
        end,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final m = minute + second / 60;
    hand(((hour % 12) + m / 60) / 12, 0.45, r * 0.075, hourHand);
    hand(m / 60, 0.66, r * 0.05, minuteHand);
    if (showSeconds) {
      hand(second / 60, 0.70, r * 0.016, secondHand);
      final a = second / 60 * 2 * math.pi;
      canvas.drawCircle(c + Offset(math.sin(a), -math.cos(a)) * r * 0.70, r * 0.03, Paint()..color = secondHand);
    }
    canvas.drawCircle(c, r * 0.04, Paint()..color = showSeconds ? secondHand : hourHand);
  }

  @override
  bool shouldRepaint(AnalogClockPainter old) =>
      old.hour != hour ||
      old.minute != minute ||
      old.second != second ||
      old.showSeconds != showSeconds ||
      old.face != face ||
      old.hourHand != hourHand;
}
