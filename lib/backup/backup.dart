import 'dart:convert';

import 'package:drift/drift.dart';

import '../database.dart';

class BackupException implements Exception {
  BackupException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Export and import of the whole database as one JSON file (ADR 0002).
/// Covers every table in `allTables`, so new tables need no change here.
class Backup {
  Backup(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  /// Raw SQL values per row. shortcut: blob columns are not supported (jsonEncode throws), add base64 when a table gets one.
  Future<String> export() async => jsonEncode({
        'app': 'rep_plate',
        'schemaVersion': _db.schemaVersion,
        'tables': {
          for (final t in _db.allTables)
            t.actualTableName: [
              for (final row in await _db.customSelect('SELECT * FROM "${t.actualTableName}"').get())
                row.data,
            ],
        },
      });

  /// Replaces all data with the backup. All or nothing: on any error the old data stays.
  Future<void> import(String json) async {
    final Map<String, dynamic> tables;
    try {
      final backup = jsonDecode(json) as Map<String, dynamic>;
      if (backup['app'] != 'rep_plate') throw const FormatException();
      final version = backup['schemaVersion'] as int;
      if (version > _db.schemaVersion) {
        throw BackupException(
            'This backup comes from a newer version of the app (schema $version). Update the app first.');
      }
      tables = backup['tables'] as Map<String, dynamic>;
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException('This file is not a Rep & Plate backup.');
    }

    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in _db.allTables) {
        await _db.customUpdate('DELETE FROM "${t.actualTableName}"',
            updates: {t}, updateKind: UpdateKind.delete);
      }
      for (final t in _db.allTables) {
        // A table missing from an older backup stays empty.
        for (final row in (tables[t.actualTableName] as List? ?? []).cast<Map<String, dynamic>>()) {
          // Column names go into SQL text, so only known names pass.
          final unknown = row.keys.where((c) => !t.columnsByName.containsKey(c));
          if (unknown.isNotEmpty) {
            throw BackupException('Unknown column ${unknown.first} in ${t.actualTableName}.');
          }
          final columns = row.keys.map((c) => '"$c"').join(', ');
          final marks = List.filled(row.length, '?').join(', ');
          await _db.customInsert('INSERT INTO "${t.actualTableName}" ($columns) VALUES ($marks)',
              variables: [for (final v in row.values) Variable(v)], updates: {t});
        }
      }
    });
    _changed();
  }
}
