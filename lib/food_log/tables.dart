import 'package:drift/drift.dart';

import '../nutrition/nutrients.dart';
import '../nutrition/tables.dart';

/// Stored as index: append only.
/// shortcut: fixed four Meal Slots, replace with a Meal Slots table when the user can rename/add/remove them.
enum MealSlot {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner'),
  snack('Snack');

  const MealSlot(this.label);
  final String label;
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
  IntColumn get slot => intEnum<MealSlot>()();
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
