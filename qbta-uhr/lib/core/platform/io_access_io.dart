import 'dart:io';

import '../util/app_paths.dart';

/// IO-Implementierung: echte Dateisystemzugriffe.
Future<void> writeFileBytes(String path, List<int> bytes) => File(path).writeAsBytes(bytes);

/// Kopiert einen importierten Klang in das private App-Verzeichnis und liefert
/// die zugehörige Sound-ID (`file:<Pfad>`), oder `null` bei Fehlern.
Future<String?> copyImportedSound(String sourcePath) async {
  try {
    final base = await appDataDirectoryPath();
    final dir = Directory('$base/sounds');
    await dir.create(recursive: true);
    final name = sourcePath.split(RegExp(r'[\\/]')).last;
    final target = '${dir.path}${Platform.pathSeparator}${DateTime.now().millisecondsSinceEpoch}_$name';
    await File(sourcePath).copy(target);
    return 'file:$target';
  } catch (_) {
    return null;
  }
}
