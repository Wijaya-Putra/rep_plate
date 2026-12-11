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
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          // An old Foods table can lack the barcode column.
          final cols = await customSelect("PRAGMA table_info('foods')").get();
          final needsBarcode = cols.isNotEmpty && !cols.any((c) => c.read<String>('name') == 'barcode');
          for (final t in allTables) {
            await m.createTable(t);
          }
          if (needsBarcode) await m.addColumn(foods, foods.barcode);
        },
        beforeOpen: (_) => seedMealSlots(this),
      );
}
