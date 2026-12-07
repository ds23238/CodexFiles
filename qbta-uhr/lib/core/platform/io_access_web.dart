/// Web-Implementierung: kein Dateisystemzugriff.
Future<void> writeFileBytes(String path, List<int> bytes) async {}

/// Eigene Klangdateien können im Web nicht dauerhaft gespeichert werden.
Future<String?> copyImportedSound(String sourcePath) async => null;
