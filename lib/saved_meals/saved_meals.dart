import 'package:drift/drift.dart';

import '../database.dart';
import '../food_log/food_log.dart';
import '../nutrition/nutrition.dart';

class SavedMealItem {
  const SavedMealItem(this.food, this.grams);
  final Food food;
  final double grams;

  /// The eaten amount of each nutrient; N/A ones are left out.
  Nutrients get amounts => {for (final e in food.per100g.entries) e.key: e.value * grams / 100};
}

class SavedMeal {
  const SavedMeal(this.id, this.name, this.items);
  final int id;
  final String name;
  final List<SavedMealItem> items;
}

/// Saved Meals: named groups of Foods with amounts, logged in one action.
class SavedMeals {
  SavedMeals(this._db, this._changed, this._foodLog);

  final AppDatabase _db;
  final void Function() _changed;
  final FoodLog _foodLog;

  Future<int> create(String name, List<(int foodId, double grams)> items) async {
    final id = await _db.transaction(() async {
      final id = await _db.into(_db.savedMeals).insert(SavedMealsCompanion.insert(name: name));
      await _insertItems(id, items);
      return id;
    });
    _changed();
    return id;
  }

  /// Replaces the name and all items.
  Future<void> update(int id, String name, List<(int foodId, double grams)> items) async {
    await _db.transaction(() async {
      await (_db.update(_db.savedMeals)..where((m) => m.id.equals(id))).write(SavedMealsCompanion(name: Value(name)));
      await (_db.delete(_db.savedMealItems)..where((i) => i.mealId.equals(id))).go();
      await _insertItems(id, items);
    });
    _changed();
  }

  Future<void> _insertItems(int mealId, List<(int, double)> items) async {
    for (final (foodId, grams) in items) {
      await _db.into(_db.savedMealItems).insert(SavedMealItemsCompanion.insert(mealId: mealId, foodId: foodId, grams: grams));
    }
  }

  Future<void> delete(int id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.savedMealItems)..where((i) => i.mealId.equals(id))).go();
      await (_db.delete(_db.savedMeals)..where((m) => m.id.equals(id))).go();
    });
    _changed();
  }

  Future<List<SavedMeal>> all() async {
    final foods = {for (final f in await Nutrition(_db, _changed).foods()) f.id: f};
    final items = await (_db.select(_db.savedMealItems)..orderBy([(i) => OrderingTerm.asc(i.id)])).get();
    final meals = await (_db.select(_db.savedMeals)..orderBy([(m) => OrderingTerm.asc(m.name)])).get();
    return [
      for (final m in meals)
        SavedMeal(m.id, m.name, [
          for (final i in items.where((i) => i.mealId == m.id)) SavedMealItem(foods[i.foodId]!, i.grams),
        ]),
    ];
  }

  Future<void> rename(int id, String name) async {
    await (_db.update(_db.savedMeals)..where((m) => m.id.equals(id))).write(SavedMealsCompanion(name: Value(name)));
    _changed();
  }

  /// Logs one Food Log Entry per item, each with the Food's current values and its own Accuracy Level.
  /// [skip] holds the positions of the items that the user did not eat. Returns the entry ids.
  Future<List<int>> log(int id, {required DateTime at, required int slot, Set<int> skip = const {}}) async {
    final meal = (await all()).firstWhere((m) => m.id == id);
    return _foodLog.logAll([
      for (final (n, i) in meal.items.indexed)
        if (!skip.contains(n)) (i.food, i.grams),
    ], at: at, slot: slot);
  }

  /// The Foods logged on [day], with the grams of each Food added up; with [slot], of that Meal Slot only.
  /// Entries without a Food (Quick Add, deleted Food) are left out.
  Future<List<SavedMealItem>> itemsLoggedOn(DateTime day, {int? slot}) async {
    final grams = <int, double>{};
    for (final e in await _foodLog.entries(day)) {
      if (slot != null && e.slotId != slot) continue;
      if (e.foodId case final id?) grams[id] = (grams[id] ?? 0) + e.grams;
    }
    final foods = {for (final f in await Nutrition(_db, _changed).foods()) f.id: f};
    return [for (final MapEntry(:key, :value) in grams.entries) SavedMealItem(foods[key]!, value)];
  }
}
