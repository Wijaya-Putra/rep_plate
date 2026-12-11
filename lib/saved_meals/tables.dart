import 'package:drift/drift.dart';

import '../nutrition/tables.dart';

@DataClassName('SavedMealRow')
class SavedMeals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

/// One Food with an amount inside a Saved Meal.
@DataClassName('SavedMealItemRow')
class SavedMealItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mealId => integer().references(SavedMeals, #id)();
  IntColumn get foodId => integer().references(Foods, #id)();
  RealColumn get grams => real()();
}
