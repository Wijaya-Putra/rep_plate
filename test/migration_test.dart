import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

/// Builds a database file in the old shape: the current tables, minus what later versions added.
Future<File> _oldDatabase(Directory dir, int version, List<String> drops) async {
  final file = File('${dir.path}/old.sqlite');
  final db = AppDatabase(NativeDatabase(file));
  await db.customSelect('select 1').get(); // creates all tables
  for (final sql in drops) {
    await db.customStatement(sql);
  }
  await db.customStatement('PRAGMA user_version = $version');
  await db.close();
  return file;
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('rep_plate_migration'));
  tearDown(() => dir.delete(recursive: true));

  // v8: no barcode column, no review settings, no auto backup. v9: adds barcode and review settings.
  for (final (version, drops) in [
    (8, ['ALTER TABLE foods DROP COLUMN barcode', 'DROP TABLE review_settings_rows', 'DROP TABLE auto_backup_rows']),
    (9, ['DROP TABLE auto_backup_rows']),
  ]) {
    test('upgrades from schema v$version to v10 and works', () async {
      final file = await _oldDatabase(dir, version, drops);
      final app = AppLayer(AppDatabase(NativeDatabase(file)));
      await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 130});
      expect(await app.autoBackup.folder(), isNull);
      expect((await app.weeklyReview.settings()).reviewDay, DateTime.sunday);
      expect((await app.barcodes.scan('x')), isNull);
      await app.close();
    });
  }
}
