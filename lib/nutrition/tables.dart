import 'package:drift/drift.dart';

import 'nutrients.dart';

/// One nullable column per [Nutrient], values per 100 g. NULL is N/A, never 0.
/// Getter names must equal the [Nutrient] enum names.
mixin NutrientColumns on Table {
  RealColumn get energyKcal => real().nullable()();
  RealColumn get proteinG => real().nullable()();
  RealColumn get carbohydrateG => real().nullable()();
  RealColumn get sugarG => real().nullable()();
  RealColumn get fiberG => real().nullable()();
  RealColumn get fatG => real().nullable()();
  RealColumn get saturatedFatG => real().nullable()();
  RealColumn get sodiumMg => real().nullable()();
  RealColumn get cholesterolMg => real().nullable()();
  RealColumn get potassiumMg => real().nullable()();
  RealColumn get calciumMg => real().nullable()();
  RealColumn get phosphorusMg => real().nullable()();
  RealColumn get ironMg => real().nullable()();
  RealColumn get zincMg => real().nullable()();
  RealColumn get copperMg => real().nullable()();
  RealColumn get vitaminAUg => real().nullable()();
  RealColumn get thiaminMg => real().nullable()();
  RealColumn get riboflavinMg => real().nullable()();
  RealColumn get niacinMg => real().nullable()();
  RealColumn get vitaminCMg => real().nullable()();
}

/// Enum columns store the index: append new values, never reorder.
@DataClassName('FoodRow')
class Foods extends Table with NutrientColumns {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get source => intEnum<FoodSource>()();
  TextColumn get barcode => text().nullable()();

  /// The Usual portion in grams: the default Serving of a Saved Food. NULL: none set.
  RealColumn get usualGrams => real().nullable()();
}

/// A named amount of a Food, such as "1 potong = 25 g".
@DataClassName('ServingRow')
class Servings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get foodId => integer().references(Foods, #id)();
  TextColumn get name => text()();
  RealColumn get grams => real()();
  BoolColumn get weighed => boolean()();
}
