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
  const noSpec65 = [
    'ALTER TABLE profiles DROP COLUMN name',
    'ALTER TABLE profiles DROP COLUMN photo_base64',
    'ALTER TABLE workouts DROP COLUMN name',
    'ALTER TABLE workout_exercises DROP COLUMN superset_group',
    'ALTER TABLE workout_exercises DROP COLUMN note',
    'ALTER TABLE workout_exercises DROP COLUMN rest_seconds',
    'ALTER TABLE exercises DROP COLUMN rest_seconds',
    'DROP TABLE app_settings_rows',
  ];
  for (final (name, version, drops) in [
    ('the design line v8', 8, [...noSpec65, noBarcode, noReview, noBackup]),
    ('main v8', 8, [...noSpec65, noCalories, noBarcode, noReview, noBackup]),
    ('main v9', 9, [...noSpec65, noCalories, noBackup]),
    ('main v10', 10, [...noSpec65, noCalories]),
    ('v11', 11, noSpec65),
  ]) {
    test('upgrades from $name to v13 and works', () async {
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

  test('v11 data survives the upgrade to v13', () async {
    final file = await _oldDatabase(dir, 11, [
      ...noSpec65,
      'INSERT INTO profiles (id, sex, age_years, height_cm, weight_kg, activity, goal, rate_kg_per_week) '
          'VALUES (1, 0, 30, 170, 70, 1, 0, 0.5)',
      'INSERT INTO workouts (id, started_at, duration_seconds) VALUES (5, 1700000000, 3600)',
      'INSERT INTO review_settings_rows (id, week_start_day) VALUES (1, 7)',
    ]);
    final db = AppDatabase(NativeDatabase(file));
    final app = AppLayer(db);
    final profile = (await app.profile())!;
    expect((profile.weightKg, profile.name, profile.photoBase64), (70, null, null));
    final workout = await db.select(db.workouts).getSingle();
    expect((workout.id, workout.durationSeconds, workout.name), (5, 3600, null));
    expect((await app.workoutLog.workout(5)).name, 'Workout');
    final settings = await app.settings.read();
    expect((settings.weekStartDay, settings.foodReminderOn, settings.weightReminderOn), (DateTime.sunday, false, false));
    await app.close();
  });

  test('v12 data survives the upgrade to v13', () async {
    final file = await _oldDatabase(dir, 12, [
      'ALTER TABLE workout_exercises DROP COLUMN rest_seconds',
      'INSERT INTO workouts (id, started_at, duration_seconds) VALUES (5, 1700000000, 3600)',
      'INSERT INTO workout_exercises (id, workout_id, exercise_id, position, note) VALUES (7, 5, 1, 0, \'slow\')',
    ]);
    final db = AppDatabase(NativeDatabase(file));
    final row = await db.select(db.workoutExercises).getSingle();
    expect((row.id, row.workoutId, row.note, row.restSeconds), (7, 5, 'slow', null));
    await db.close();
  });

  test('v13 users with vibrate on move to Vibrate; vibrate off moves to Off; no row means Soft sound', () async {
    for (final (insert, expected) in [
      ('INSERT INTO app_settings_rows (id, vibrate_on_rest_end) VALUES (1, 1)', RestEndAlert.vibrate),
      ('INSERT INTO app_settings_rows (id, vibrate_on_rest_end) VALUES (1, 0)', RestEndAlert.off),
      ('select 1', RestEndAlert.softSound),
    ]) {
      final file = await _oldDatabase(dir, 13, ['ALTER TABLE app_settings_rows DROP COLUMN rest_end_alert', insert]);
      final app = AppLayer(AppDatabase(NativeDatabase(file)));
      expect((await app.settings.read()).restEndAlert, expected);
      await app.close();
      await file.delete();
    }
  });

  test('v14 settings survive the upgrade to v15; the Eating Window starts off', () async {
    final file = await _oldDatabase(dir, 14, [
      'ALTER TABLE app_settings_rows DROP COLUMN eating_window_on',
      'ALTER TABLE app_settings_rows DROP COLUMN eating_window_start',
      'ALTER TABLE app_settings_rows DROP COLUMN eating_window_length',
      'INSERT INTO app_settings_rows (id, default_rest_seconds) VALUES (1, 120)',
    ]);
    final app = AppLayer(AppDatabase(NativeDatabase(file)));
    final s = await app.settings.read();
    expect((s.defaultRest.inSeconds, s.eatingWindowOn, s.eatingWindow.start, s.eatingWindow.length), (120, false, 720, 480));
    await app.close();
  });

  test('v14 Routines keep working: the old rep number is Min reps with no Max', () async {
    final file = await _oldDatabase(dir, 14, [
      'ALTER TABLE routine_sets DROP COLUMN max_reps',
      'ALTER TABLE workout_sets DROP COLUMN target_min_reps',
      'ALTER TABLE workout_sets DROP COLUMN target_max_reps',
      "INSERT INTO routines (id, name, position) VALUES (1, 'Push', 0)",
      'INSERT INTO routine_exercises (id, routine_id, exercise_id, position) VALUES (1, 1, 1, 0)',
      'INSERT INTO routine_sets (id, routine_exercise_id, type, reps) VALUES (1, 1, 0, 8)',
    ]);
    final db = AppDatabase(NativeDatabase(file));
    final set = await db.select(db.routineSets).getSingle();
    expect((set.reps, set.maxReps), (8, null));
    await db.close();
  });

  test('v16 Routines get the dumbbell icon', () async {
    final file = await _oldDatabase(dir, 16, [
      'ALTER TABLE routines DROP COLUMN icon',
      "INSERT INTO routines (id, name, position) VALUES (1, 'Push', 0)",
    ]);
    final app = AppLayer(AppDatabase(NativeDatabase(file)));
    expect((await app.routines.routine(1)).icon, RoutineIcon.dumbbell);
    await app.close();
  });

  test('v17 settings survive the upgrade to v18; Calories Burnt count in the calories left, the Sugar Target is 50 g', () async {
    final file = await _oldDatabase(dir, 17, [
      'ALTER TABLE app_settings_rows DROP COLUMN add_burnt_to_left',
      'ALTER TABLE app_settings_rows DROP COLUMN sugar_target_g',
      'INSERT INTO app_settings_rows (id, default_rest_seconds) VALUES (1, 120)',
    ]);
    final app = AppLayer(AppDatabase(NativeDatabase(file)));
    final s = await app.settings.read();
    expect((s.defaultRest.inSeconds, s.addBurntToLeft, s.sugarTargetG), (120, true, 50));
    await app.close();
  });

  test('a v17 database gets Skipped Meal Slots; its entries stay', () async {
    final file = await _oldDatabase(dir, 17, [
      'DROP TABLE skipped_meal_slots',
      'INSERT INTO food_log_entries (food_name, source, grams, eaten_at, slot, energy_kcal) '
          "VALUES ('Nasi', 0, 100, ${DateTime(2026, 12, 10, 12).millisecondsSinceEpoch ~/ 1000}, 1, 180)",
    ]);
    final app = AppLayer(AppDatabase(NativeDatabase(file)));
    final day = DateTime(2026, 12, 10);
    expect((await app.foodLog.entries(day)).single.foodName, 'Nasi');
    await app.foodLog.skip(day, 2);
    expect(await app.foodLog.skippedOn(day), {2});
    await app.close();
  });
}
