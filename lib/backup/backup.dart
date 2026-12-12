import 'dart:convert';

import 'package:drift/drift.dart';

import '../database.dart';
import '../format.dart';
import '../review/clock.dart';

class BackupException implements Exception {
  BackupException(this.message);
  final String message;

  static const damaged = "It isn't a Rep & Plate backup, or it's damaged.";

  @override
  String toString() => message;
}

/// What a backup file holds. [savedOn] is null for a file from before the date was stored.
typedef BackupInfo = ({DateTime? savedOn, int foodEntries, int workouts, int weightEntries});

/// Export and import of the whole database as one JSON file (ADR 0002).
/// Covers every table in `allTables`, so new tables need no change here.
class Backup {
  Backup(this._db, this._changed, this._clock);

  final AppDatabase _db;
  final Future<void> Function() _changed;
  final Clock _clock;

  /// Raw SQL values per row. shortcut: blob columns are not supported (jsonEncode throws), add base64 when a table gets one.
  Future<String> export() async => jsonEncode({
        'app': 'rep_plate',
        'schemaVersion': _db.schemaVersion,
        'savedOn': isoDate(_clock.now()),
        'tables': {
          for (final t in _db.allTables)
            t.actualTableName: [
              for (final row in await _db.customSelect('SELECT * FROM "${t.actualTableName}"').get())
                row.data,
            ],
        },
      });

  /// Checks a backup file without changing anything. Throws [BackupException] when the app cannot import it.
  BackupInfo read(String json) {
    final (:savedOn, :tables) = _parse(json);
    int rows(TableInfo t) => tables[t.actualTableName]?.length ?? 0;
    return (
      savedOn: savedOn,
      foodEntries: rows(_db.foodLogEntries),
      workouts: rows(_db.workouts),
      weightEntries: rows(_db.weightEntries),
    );
  }

  ({DateTime? savedOn, Map<String, List<Map<String, dynamic>>> tables}) _parse(String json) {
    try {
      final backup = jsonDecode(json) as Map<String, dynamic>;
      if (backup['app'] != 'rep_plate') throw const FormatException();
      final version = backup['schemaVersion'] as int;
      if (version > _db.schemaVersion) {
        throw BackupException('This backup comes from a newer version of the app. Update the app first.');
      }
      return (
        savedOn: DateTime.tryParse(backup['savedOn'] as String? ?? ''),
        tables: {
          for (final e in (backup['tables'] as Map<String, dynamic>).entries)
            e.key: (e.value as List).cast<Map<String, dynamic>>(),
        },
      );
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException(BackupException.damaged);
    }
  }

  /// Replaces all data with the backup. All or nothing: on any error the old data stays.
  Future<void> import(String json) async {
    final tables = _parse(json).tables;
    await _db.transaction(() async {
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in _db.allTables) {
        await _db.customUpdate('DELETE FROM "${t.actualTableName}"',
            updates: {t}, updateKind: UpdateKind.delete);
      }
      for (final t in _db.allTables) {
        // A table missing from an older backup stays empty.
        for (final row in tables[t.actualTableName] ?? const <Map<String, dynamic>>[]) {
          // Column names go into SQL text, so only known names pass.
          final unknown = row.keys.where((c) => !t.columnsByName.containsKey(c));
          if (unknown.isNotEmpty) {
            throw BackupException(BackupException.damaged);
          }
          final columns = row.keys.map((c) => '"$c"').join(', ');
          final marks = List.filled(row.length, '?').join(', ');
          await _db.customInsert('INSERT INTO "${t.actualTableName}" ($columns) VALUES ($marks)',
              variables: [for (final v in row.values) Variable(v)], updates: {t});
        }
      }
    });
    await _changed();
  }
}
