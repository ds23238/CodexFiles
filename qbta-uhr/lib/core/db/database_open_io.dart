import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'database.dart';

/// IO-Implementierung: SQLite-Datei im privaten App-Verzeichnis.
Future<AppDatabase> openAppDatabase(String? dirPath) async => AppDatabase(
  NativeDatabase.createInBackground(
    File('${dirPath!}${Platform.pathSeparator}qbta_uhr.sqlite'),
    setup: (db) {
      db.execute('PRAGMA journal_mode = WAL;');
      db.execute('PRAGMA busy_timeout = 5000;');
    },
  ),
);

/// Für Tests: flüchtige Datenbank im Speicher.
AppDatabase appDatabaseMemory() =>
    AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
