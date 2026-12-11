import 'package:drift/drift.dart';

import '../database.dart';
import 'nutrition.dart';

typedef Ingredient = ({Food food, double grams});

/// Recipes: raw ingredient Foods by weight plus cooked weight become one Food per 100 g of the cooked dish.
class Recipes {
  Recipes(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  /// Creates the Recipe and its Food. Log the Food by weighing the portion.
  Future<Food> create(String name, List<Ingredient> ingredients, double cookedGrams) async {
    _check(ingredients, cookedGrams);
    final food = await _db.transaction(() async {
      final f = await Nutrition(_db, () {}).addFood(name, _sourceOf(ingredients), _per100g(ingredients, cookedGrams));
      await _db.into(_db.recipes).insert(RecipesCompanion.insert(foodId: Value(f.id), cookedGrams: cookedGrams));
      await _saveIngredients(f.id, ingredients);
      return f;
    });
    _changed();
    return food;
  }

  /// Replaces ingredients and cooked weight. Past Food Log Entries keep their copy of the old values.
  Future<Food> update(Food recipe, String name, List<Ingredient> ingredients, double cookedGrams) async {
    _check(ingredients, cookedGrams);
    final source = _sourceOf(ingredients), per100g = _per100g(ingredients, cookedGrams);
    await _db.transaction(() async {
      await (_db.update(_db.foods)..where((f) => f.id.equals(recipe.id))).write(RawValuesInsertable({
        ...FoodsCompanion(name: Value(name), source: Value(source)).toColumns(true),
        ...nutrientColumns(per100g),
      }));
      await (_db.update(_db.recipes)..where((r) => r.foodId.equals(recipe.id)))
          .write(RecipesCompanion(cookedGrams: Value(cookedGrams)));
      await (_db.delete(_db.recipeIngredients)..where((i) => i.recipeId.equals(recipe.id))).go();
      await _saveIngredients(recipe.id, ingredients);
    });
    _changed();
    return Food(recipe.id, name, source, per100g);
  }

  /// Ingredients and cooked weight of a Recipe Food; null when the Food is not a Recipe.
  Future<({List<Ingredient> ingredients, double cookedGrams})?> of(Food recipe) async {
    final r = await (_db.select(_db.recipes)..where((r) => r.foodId.equals(recipe.id))).getSingleOrNull();
    if (r == null) return null;
    final rows = await (_db.select(_db.recipeIngredients).join([
      innerJoin(_db.foods, _db.foods.id.equalsExp(_db.recipeIngredients.ingredientId)),
    ])
          ..where(_db.recipeIngredients.recipeId.equals(recipe.id))
          ..orderBy([OrderingTerm.asc(_db.recipeIngredients.id)]))
        .get();
    return (
      ingredients: [
        for (final row in rows)
          (
            food: Food(row.readTable(_db.foods).id, row.readTable(_db.foods).name, row.readTable(_db.foods).source,
                nutrientsOf(row.readTable(_db.foods))),
            grams: row.readTable(_db.recipeIngredients).grams,
          ),
      ],
      cookedGrams: r.cookedGrams,
    );
  }

  Future<void> _saveIngredients(int recipeId, List<Ingredient> ingredients) async {
    for (final i in ingredients) {
      await _db.into(_db.recipeIngredients).insert(RecipeIngredientsCompanion.insert(
          recipeId: recipeId, ingredientId: i.food.id, grams: i.grams));
    }
  }

  void _check(List<Ingredient> ingredients, double cookedGrams) {
    if (ingredients.isEmpty) throw ArgumentError('A Recipe needs at least one ingredient');
    if (cookedGrams <= 0 || ingredients.any((i) => i.grams <= 0)) throw ArgumentError('Weights must be above 0');
  }

  /// Ingredient totals ÷ cooked weight × 100. A nutrient N/A in any ingredient is N/A for the Recipe.
  Nutrients _per100g(List<Ingredient> ingredients, double cookedGrams) => {
        for (final n in Nutrient.values)
          if (ingredients.every((i) => i.food.per100g[n] != null))
            n: ingredients.fold(0.0, (s, i) => s + i.food.per100g[n]! * i.grams / 100) / cookedGrams * 100,
      };

  /// The least trusted ingredient source decides: label < estimate < mealPhoto.
  FoodSource _sourceOf(List<Ingredient> ingredients) =>
      ingredients.map((i) => i.food.source).reduce((a, b) => a.index >= b.index ? a : b);
}
