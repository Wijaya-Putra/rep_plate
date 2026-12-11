import 'package:drift/drift.dart';

import 'tables.dart';

/// Marks a Food as a Recipe and keeps its cooked weight.
@DataClassName('RecipeRow')
class Recipes extends Table {
  IntColumn get foodId => integer().references(Foods, #id)();
  RealColumn get cookedGrams => real()();

  @override
  Set<Column> get primaryKey => {foodId};
}

class RecipeIngredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recipeId => integer().references(Foods, #id)();
  IntColumn get ingredientId => integer().references(Foods, #id)();
  RealColumn get grams => real()();
}
