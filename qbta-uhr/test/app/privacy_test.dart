import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Datenschutz-Prüfung (docs/PLAN.md, Abschnitt 3): Der App-Code darf keine
/// Netzwerk-APIs verwenden. Ergänzt durch tool/check_privacy.sh im CI.
void main() {
  final forbidden = <RegExp>[
    RegExp(r'''import\s+['"]package:(http|dio|web_socket_channel|grpc|firebase_\w+|sentry\w*|google_fonts)/'''),
    RegExp(r'\bHttpClient\b'),
    RegExp(r'\bWebSocket\b'),
    RegExp(r'\bRawDatagramSocket\b'),
    RegExp(r'\b(Raw)?Socket\.connect\b'),
    RegExp(r'\bServerSocket\b'),
    RegExp(r'\bInternetAddress\b'),
    RegExp(r'\bUrlSource\b'),
  ];

  test('kein Netzwerkcode in lib/', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      for (final r in forbidden) {
        if (r.hasMatch(text)) offenders.add('${f.path}: ${r.pattern}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('Android-Manifest entfernt INTERNET und fordert sie nicht an', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android.permission.INTERNET" tools:node="remove"'));
    expect(RegExp(r'<uses-permission android:name="android.permission.INTERNET"\s*/>').hasMatch(manifest), isFalse);
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('Flatpak-Manifest gewährt kein Netzwerk', () {
    final f = File('packaging/flatpak/de.qbta.Uhr.yml');
    expect(f.existsSync(), isTrue);
    final args = f.readAsLinesSync().where((l) => !l.trimLeft().startsWith('#'));
    expect(args.where((l) => l.contains('--share=network')), isEmpty);
  });
}
