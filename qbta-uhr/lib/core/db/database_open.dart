/// Plattformabhängiges Öffnen der Datenbank:
/// * IO-Plattformen: SQLite-Datei im App-Verzeichnis
/// * Web: SQLite über WASM (Speicherung je nach Browser in OPFS/IndexedDB)
export 'database_open_io.dart' if (dart.library.html) 'database_open_web.dart';
