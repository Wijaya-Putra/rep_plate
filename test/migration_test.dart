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

  // Both release lines numbered their own v8: one added Calories Burnt, the other (main) did not.
  const noBarcode = 'ALTER TABLE foods DROP COLUMN barcode';
  const noCalories = 'ALTER TABLE workouts DROP COLUMN calories_burnt_override';
  const noReview = 'DROP TABLE review_settings_rows';
  const noBackup = 'DROP TABLE auto_backup_rows';
  for (final (name, version, drops) in [
    ('the design line v8', 8, [noBarcode, noReview, noBackup]),
    ('main v8', 8, [noCalories, noBarcode, noReview, noBackup]),
    ('main v9', 9, [noCalories, noBackup]),
    ('main v10', 10, [noCalories]),
  ]) {
    test('upgrades from $name to v11 and works', () async {
      final file = await _oldDatabase(dir, version, drops);
      final app = AppLayer(AppDatabase(NativeDatabase(file)));
      await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 130});
      expect(await app.autoBackup.folder(), isNull);
      expect((await app.weeklyReview.settings()).reviewDay, DateTime.sunday);
      expect(await app.barcodes.scan('x'), isNull);
      final workout = await app.workoutLog.startWorkout();
      expect((await app.workoutLog.workout(workout)).caloriesBurntOverride, isNull);
      await app.close();
    });
  }
}
