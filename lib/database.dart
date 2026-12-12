import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'food_log/food_log.dart' show seedMealSlots;
import 'food_log/tables.dart';
import 'nutrition/nutrients.dart';
import 'nutrition/recipe_tables.dart';
import 'nutrition/tables.dart';
import 'review/tables.dart';
import 'saved_meals/tables.dart';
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
  BoolColumn get vibrateOnRestEnd => boolean().withDefault(const Constant(true))();
  BoolColumn get foodReminderOn => boolean().withDefault(const Constant(false))();
  IntColumn get foodReminderMinute1 => integer().withDefault(const Constant(12 * 60 + 30))();
  IntColumn get foodReminderMinute2 => integer().withDefault(const Constant(19 * 60 + 30))();
  BoolColumn get weightReminderOn => boolean().withDefault(const Constant(false))();
  IntColumn get weightReminderDay => integer().withDefault(const Constant(DateTime.monday))();
  IntColumn get weightReminderMinute => integer().withDefault(const Constant(7 * 60))();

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

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Profiles, WeightEntries, Foods, MealSlots, FoodLogEntries, Exercises, Servings, EntryServings,
    TargetOverrides, Workouts, WorkoutExercises, WorkoutSets, SavedMeals, SavedMealItems, Recipes, RecipeIngredients,
    Routines, RoutineExercises, RoutineSets, ReviewSettingsRows, AutoBackupRows, AppSettingsRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'rep_plate'));

  @override
  int get schemaVersion => 12;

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
        },
        beforeOpen: (_) => seedMealSlots(this),
      );
}
