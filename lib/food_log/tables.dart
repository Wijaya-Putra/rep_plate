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

/// A Skipped Meal Slot: the user chose not to eat in [slot] on [day] (local midnight).
/// A Meal Slot with entries on that day has no row.
@DataClassName('SkippedMealSlotRow')
class SkippedMealSlots extends Table {
  DateTimeColumn get day => dateTime()();
  IntColumn get slot => integer().references(MealSlots, #id)();

  @override
  Set<Column> get primaryKey => {day, slot};
}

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

/// The Serving a Food Log Entry was logged in, copied at log time.
/// An entry without a row was logged in grams, so its amount is weighed.
@DataClassName('EntryServingRow')
class EntryServings extends Table {
  IntColumn get entryId => integer().references(FoodLogEntries, #id)();
  TextColumn get name => text()();
  RealColumn get count => real()();
  BoolColumn get weighed => boolean()();

  @override
  Set<Column> get primaryKey => {entryId};
}
