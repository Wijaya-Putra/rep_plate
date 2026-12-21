import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'food_log/food_log.dart' show seedMealSlots;
import 'food_log/tables.dart';
import 'nutrition/nutrients.dart';
import 'nutrition/recipe_tables.dart';
import 'nutrition/tables.dart';
import 'review/tables.dart';
import 'saved_meals/tables.dart';
import 'settings.dart' show defaultSugarTargetG;
import 'targets.dart';
import 'targets/tables.dart';
import 'training/tables.dart';

export 'review/tables.dart';

part 'database.g.dart';

/// One row only (id 1): app options. No row means all defaults. Times are minutes after midnight.
/// The first day of the week is `ReviewSettingsRows.weekStartDay`, so old data and old backups keep it.
@DataClassName('AppSettingsRow')
class AppSettingsRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get defaultRestSeconds => integer().withDefault(const Constant(90))();
  BoolColumn get keepScreenOn => boolean().withDefault(const Constant(true))();
  /// Replaced by [restEndAlert]; only read once, by the upgrade to v14.
  BoolColumn get vibrateOnRestEnd => boolean().withDefault(const Constant(true))();
  /// `RestEndAlert` index: 0 Off, 1 Vibrate, 2 Soft sound, 3 Alarm sound.
  IntColumn get restEndAlert => integer().withDefault(const Constant(2))();
  BoolColumn get foodReminderOn => boolean().withDefault(const Constant(false))();
  IntColumn get foodReminderMinute1 => integer().withDefault(const Constant(12 * 60 + 30))();
  IntColumn get foodReminderMinute2 => integer().withDefault(const Constant(19 * 60 + 30))();
  BoolColumn get weightReminderOn => boolean().withDefault(const Constant(false))();
  IntColumn get weightReminderDay => integer().withDefault(const Constant(DateTime.monday))();
  IntColumn get weightReminderMinute => integer().withDefault(const Constant(7 * 60))();
  BoolColumn get eatingWindowOn => boolean().withDefault(const Constant(false))();
  /// Minutes after midnight, and the eating minutes.
  IntColumn get eatingWindowStart => integer().withDefault(const Constant(12 * 60))();
  IntColumn get eatingWindowLength => integer().withDefault(const Constant(8 * 60))();
  /// Whether the calories left for a day include Calories Burnt.
  BoolColumn get addBurntToLeft => boolean().withDefault(const Constant(true))();
  /// The Sugar Target: a daily limit in grams.
  IntColumn get sugarTargetG => integer().withDefault(const Constant(defaultSugarTargetG))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row only (id 1): the user's profile and Goal.
/// Enum columns store the index: append new enum values, never reorder.
@DataClassName('ProfileRow')
class Profiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get sex => intEnum<Sex>()();
  IntColumn get ageYears => integer()();
  RealColumn get heightCm => real()();
  RealColumn get weightKg => real()();
  IntColumn get activity => intEnum<ActivityLevel>()();
  IntColumn get goal => intEnum<Goal>()();
  RealColumn get rateKgPerWeek => real()();
  TextColumn get name => text().nullable()();

  /// Small JPEG as base64 text, so that the JSON backup includes it.
  TextColumn get photoBase64 => text().nullable()();

  RealColumn get goalWeightKg => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Profiles, WeightEntries, Foods, MealSlots, SkippedMealSlots, FoodLogEntries, Exercises, Servings, EntryServings,
    TargetOverrides, Workouts, WorkoutExercises, WorkoutSets, SavedMeals, SavedMealItems, Recipes, RecipeIngredients,
    Routines, RoutineExercises, RoutineSets, ReviewSettingsRows, AutoBackupRows, AppSettingsRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'rep_plate'));

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // Add what is absent instead of going version by version: two release lines both had a v8,
          // and test fixtures build old versions from the current schema.
          for (final t in allTables) {
            final columns = await customSelect("PRAGMA table_info('${t.actualTableName}')").get();
            if (columns.isEmpty) {
              await m.createTable(t);
              continue;
            }
            final existing = {for (final c in columns) c.read<String>('name')};
            for (final c in t.$columns) {
              if (!existing.contains(c.name)) await m.addColumn(t, c);
            }
          }
          // The old vibrate switch becomes the Rest end alert; users without a row get the default.
          if (from < 14) {
            await customStatement(
                'UPDATE app_settings_rows SET rest_end_alert = CASE vibrate_on_rest_end WHEN 1 THEN 1 ELSE 0 END');
          }
        },
        beforeOpen: (_) => seedMealSlots(this),
      );
}
