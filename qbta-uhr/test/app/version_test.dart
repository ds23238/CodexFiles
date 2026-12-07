import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qbta_uhr/app/version.dart';

void main() {
  test('appVersion entspricht pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':')[1].trim().split('+').first, appVersion);
  });
}
