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

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Profiles, WeightEntries, Foods, MealSlots, FoodLogEntries, Exercises, Servings, EntryServings,
    TargetOverrides, Workouts, WorkoutExercises, WorkoutSets, SavedMeals, SavedMealItems, Recipes, RecipeIngredients,
    Routines, RoutineExercises, RoutineSets, ReviewSettingsRows, AutoBackupRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'rep_plate'));

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // An old Foods table can lack the barcode column.
          final foodColumns = await customSelect("PRAGMA table_info('foods')").get();
          final needsBarcode =
              foodColumns.isNotEmpty && !foodColumns.any((c) => c.read<String>('name') == 'barcode');
          // Workouts exists from version 2; older databases get it below with the column.
          // Skip when present: test fixtures build old versions from the current schema.
          final columns = await customSelect('PRAGMA table_info(workouts)').get();
          if (columns.isNotEmpty && !columns.any((c) => c.read<String>('name') == 'calories_burnt_override')) {
            await m.addColumn(workouts, workouts.caloriesBurntOverride);
          }
          for (final t in allTables) {
            await m.createTable(t);
          }
          if (needsBarcode) await m.addColumn(foods, foods.barcode);
        },
        beforeOpen: (_) => seedMealSlots(this),
      );
}
