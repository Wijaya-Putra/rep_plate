import 'package:drift/drift.dart';

import '../nutrition/nutrients.dart';
import '../nutrition/tables.dart';

/// The user's Meal Slots. The defaults get ids 0-3, the indexes of the old fixed enum, so
/// entries logged before this table existed keep their slot with no data change.
@DataClassName('MealSlot')
class MealSlots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get position => integer()();
}

const defaultMealSlots = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

/// The nutrient columns hold a copy of the Food's per-100 g values at log time.
@DataClassName('FoodLogEntryRow')
class FoodLogEntries extends Table with NutrientColumns {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get foodId => integer().nullable().references(Foods, #id)();
  TextColumn get foodName => text()();
  IntColumn get source => intEnum<FoodSource>()();
  RealColumn get grams => real()();
  DateTimeColumn get eatenAt => dateTime()();

  /// A [MealSlots] id.
  IntColumn get slot => integer().references(MealSlots, #id)();
}
