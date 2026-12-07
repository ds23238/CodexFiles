import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Verbindliche Design-Tokens (docs/PLAN.md, Abschnitt 5).
abstract final class Tokens {
  static const String fontFamily = 'GoogleSansFlex';

  /// Standard-Seed des Farbschemas „QBTA“.
  static const Color seed = Color(0xFF3F6FD8);

  // Abstände (4-dp-Raster)
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;

  static const double cardRadius = 28;
  static const double chipSize = 40;
  static const double largeFab = 96;
  static const double maxContentWidth = 640;

  // Breakpoints (Material Window Size Classes)
  static const double medium = 600;
  static const double expanded = 840;

  // Bewegung
  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium4 = Duration(milliseconds: 400);
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Große Uhrziffern: leicht, rund, tabellarisch (kein Springen).
  static TextStyle clockDigits(double size, {double weight = 300}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    height: 1.05,
    letterSpacing: -size * 0.02,
    fontVariations: [
      FontVariation('wght', weight),
      const FontVariation('ROND', 100),
      FontVariation('opsz', size.clamp(6, 144).toDouble()),
    ],
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}

/// Größenklasse eines Fensters.
enum WindowClass { compact, medium, expanded }

WindowClass windowClassOf(double width) => width >= Tokens.expanded
    ? WindowClass.expanded
    : width >= Tokens.medium
    ? WindowClass.medium
    : WindowClass.compact;
