import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// IO-Implementierung: Verzeichnis wird bei Bedarf angelegt.
Future<String> appDataDirectoryPath() async {
  Directory dir;
  if (Platform.isLinux) {
    final xdg = Platform.environment['XDG_DATA_HOME'];
    final base = (xdg != null && xdg.isNotEmpty) ? xdg : '${Platform.environment['HOME']}/.local/share';
    dir = Directory('$base/qbta-uhr');
  } else if (Platform.isWindows) {
    final local = Platform.environment['LOCALAPPDATA'];
    dir = local != null ? Directory('$local\\QBTA-Uhr') : await getApplicationSupportDirectory();
  } else {
    dir = await getApplicationSupportDirectory();
  }
  if (!dir.existsSync()) dir.createSync(recursive: true);
  return dir.path;
}
