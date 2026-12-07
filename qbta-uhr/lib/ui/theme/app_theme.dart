import 'package:flutter/material.dart';

import '../../features/settings/domain/app_settings.dart';
import 'tokens.dart';

/// Seeds der wählbaren Farbschemata.
const Map<ColorSchemeChoice, Color> schemeSeeds = {
  ColorSchemeChoice.qbta: Tokens.seed,
  ColorSchemeChoice.dynamic: Tokens.seed,
  ColorSchemeChoice.blue: Color(0xFF1E88E5),
  ColorSchemeChoice.teal: Color(0xFF00897B),
  ColorSchemeChoice.green: Color(0xFF43A047),
  ColorSchemeChoice.amber: Color(0xFFFFB300),
  ColorSchemeChoice.orange: Color(0xFFF4511E),
  ColorSchemeChoice.red: Color(0xFFE53935),
  ColorSchemeChoice.pink: Color(0xFFD81B60),
  ColorSchemeChoice.purple: Color(0xFF8E24AA),
};

/// Farbschema zur Auswahl. Bei [ColorSchemeChoice.dynamic] wird die
/// Akzentfarbe des Systems (Android 12+, Material You) als Seed verwendet.
ColorScheme schemeFor(ColorSchemeChoice choice, Brightness brightness, {Color? systemAccent}) {
  final seed = choice == ColorSchemeChoice.dynamic && systemAccent != null ? systemAccent : schemeSeeds[choice]!;
  return ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
}

/// Ein einziges Theme für alle Plattformen.
///
/// `platform` ist fest auf Android gesetzt: gleiche Scroll-Physik, Übergänge
/// und Ripples auf Linux, Windows und Android (docs/PLAN.md, Abschnitt 5).
ThemeData buildTheme(ColorScheme scheme) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: Tokens.fontFamily,
    platform: TargetPlatform.android,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    splashFactory: InkRipple.splashFactory,
  );
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.cardRadius)),
      clipBehavior: Clip.antiAlias,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontFamily: Tokens.fontFamily, fontSize: 12, fontWeight: FontWeight.w500, color: scheme.onSurface),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondaryContainer,
      labelType: NavigationRailLabelType.all,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      elevation: 1,
      largeSizeConstraints: const BoxConstraints.tightFor(width: Tokens.largeFab, height: Tokens.largeFab),
    ),
    switchTheme: const SwitchThemeData(),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: Tokens.s6)),
    dialogTheme: DialogThemeData(backgroundColor: scheme.surfaceContainerHigh),
    timePickerTheme: TimePickerThemeData(backgroundColor: scheme.surfaceContainerHigh),
  );
}
