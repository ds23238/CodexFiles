import 'package:drift/wasm.dart';

import 'database.dart';

/// Web-Implementierung: SQLite über WASM. drift wählt automatisch die
/// zuverlässigste Speicherung (OPFS, Shared Worker, IndexedDB, Speicher).
Future<AppDatabase> openAppDatabase(String? dirPath) async {
  final result = await WasmDatabase.open(
    databaseName: 'qbta_uhr',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  return AppDatabase(result.resolvedExecutor);
}

/// Im Web nicht verfügbar (nur für Tests auf IO-Plattformen).
AppDatabase appDatabaseMemory() => throw UnsupportedError('In-Memory-Datenbank ist im Web nicht verfügbar.');
