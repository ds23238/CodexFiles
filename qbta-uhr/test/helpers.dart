import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/core/time/time_zones.dart';
import 'package:timezone/timezone.dart' as tz;

/// Lädt die Zeitzonendatenbank und liefert eine Zone.
tz.Location zone(String name) {
  ensureTimeZoneDatabase();
  return tz.getLocation(name);
}

DateTime utc(int y, int m, int d, [int h = 0, int min = 0, int s = 0]) => DateTime.utc(y, m, d, h, min, s);

bool _fontsLoaded = false;

/// Lädt die gebündelte Schrift und die Material-Symbole, damit Golden-Tests
/// echte Glyphen statt Platzhalterkästen zeigen.
Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  final font = FontLoader('GoogleSansFlex')..addFont(rootBundle.load('assets/fonts/GoogleSansFlex.ttf'));
  await font.load();
  // flutter_tester liegt in <flutter>/bin/cache/artifacts/engine/<plattform>/
  final engineDir = File(Platform.resolvedExecutable).parent;
  final icons = File('${engineDir.parent.parent.path}/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await loader.load();
  }
}

void setPhysicalSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
