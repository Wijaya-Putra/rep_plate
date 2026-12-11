import 'dart:io';

import 'package:drift/drift.dart';

import '../database.dart';
import '../format.dart';
import '../review/weekly_review.dart';
import 'backup.dart';

/// Writes a backup file to a chosen folder once after each Weekly Review.
class AutoBackup {
  AutoBackup(this._db, this._backup, this._review);

  final AppDatabase _db;
  final Backup _backup;
  final WeeklyReview _review;

  Future<String?> folder() async => (await _db.select(_db.autoBackupRows).getSingleOrNull())?.folder;

  Future<void> setFolder(String? path) => _db.into(_db.autoBackupRows).insertOnConflictUpdate(
      AutoBackupRowsCompanion(id: const Value(1), folder: Value(path)));

  /// Call at app start. Writes the file when a review has passed since the last backup.
  /// Returns a warning text when the write fails; the data stays and every next call retries and warns again.
  Future<String?> runIfDue() async {
    final row = await _db.select(_db.autoBackupRows).getSingleOrNull();
    if (row?.folder == null) return null;
    final due = await _review.latestReview();
    if (row!.lastReview == due) return null;
    try {
      final dir = Directory(row.folder!);
      if (!dir.existsSync()) throw const FileSystemException('Folder not found');
      final d = isoDate(due);
      await File('${dir.path}${Platform.pathSeparator}rep_plate_backup_$d.json')
          .writeAsString(await _backup.export());
    } catch (e) {
      final why = e is FileSystemException ? e.message : '$e';
      return 'Automatic backup failed ($why). Choose the backup folder again.';
    }
    await (_db.update(_db.autoBackupRows)).write(AutoBackupRowsCompanion(lastReview: Value(due)));
    return null;
  }
}
