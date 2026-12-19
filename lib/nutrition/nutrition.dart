import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../database.dart';
import 'nutrients.dart';

export 'nutrients.dart';

class Food {
  const Food(this.id, this.name, this.source, this.per100g, {this.usualGrams});
  final int id;
  final String name;
  final FoodSource source;
  final Nutrients per100g;

  /// The Usual portion in grams, if set.
  final double? usualGrams;
}

class Serving {
  const Serving(this.id, this.name, this.grams, this.weighed);
  final int id;
  final String name;
  final double grams;
  final bool weighed;
}

/// One row of the bundled TKPI 2017 table. TKPI has no sugar or saturated fat: those are N/A.
class TkpiFood {
  const TkpiFood(this.name, this.per100g);
  final String name;
  final Nutrients per100g;
}

/// Foods and their per-100 g values.
class Nutrition {
  Nutrition(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  /// Creates a Food. A nutrient absent from [per100g] is stored as N/A.
  Future<Food> addFood(String name, FoodSource source, Nutrients per100g, {double? usualGrams}) async {
    final food = await insertFood(name, source, per100g, usualGrams: usualGrams);
    _changed();
    return food;
  }

  /// [addFood] without the change notice, for use inside a transaction: a listener's query would
  /// run on the closed transaction.
  Future<Food> insertFood(String name, FoodSource source, Nutrients per100g, {double? usualGrams}) async {
    final id = await _db.into(_db.foods).insert(RawValuesInsertable({
      ...FoodsCompanion.insert(name: name, source: source, usualGrams: Value(usualGrams)).toColumns(true),
      ...nutrientColumns(per100g),
    }));
    return Food(id, name, source, Map.of(per100g), usualGrams: usualGrams);
  }

  Future<List<Food>> foods() async {
    final rows = await (_db.select(_db.foods)..orderBy([(f) => OrderingTerm.asc(f.name)])).get();
    return [for (final r in rows) Food(r.id, r.name, r.source, nutrientsOf(r), usualGrams: r.usualGrams)];
  }

  /// Adds a Serving such as "1 potong = 25 g". [weighed] is false when the grams are a guess.
  Future<Serving> addServing(Food food, String name, double grams, {required bool weighed}) async {
    final id = await _db.into(_db.servings).insert(
        ServingsCompanion.insert(foodId: food.id, name: name, grams: grams, weighed: weighed));
    _changed();
    return Serving(id, name, grams, weighed);
  }

  /// Past entries keep their copy of the old Serving.
  Future<void> updateServing(int id, String name, double grams, {required bool weighed}) async {
    await (_db.update(_db.servings)..where((s) => s.id.equals(id)))
        .write(ServingsCompanion(name: Value(name), grams: Value(grams), weighed: Value(weighed)));
    _changed();
  }

  /// Past entries keep their copy of the Serving.
  Future<void> deleteServing(int id) async {
    await (_db.delete(_db.servings)..where((s) => s.id.equals(id))).go();
    _changed();
  }

  Future<List<Serving>> servings(Food food) async {
    final rows = await (_db.select(_db.servings)
          ..where((s) => s.foodId.equals(food.id))
          ..orderBy([(s) => OrderingTerm.asc(s.name)]))
        .get();
    return [for (final r in rows) Serving(r.id, r.name, r.grams, r.weighed)];
  }

  late final Future<List<TkpiFood>> _tkpi = rootBundle.loadString('assets/tkpi/tkpi.json').then((raw) => [
        for (final r in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          TkpiFood(r['name'] as String, {
            for (final n in Nutrient.values)
              if (r[n.name] != null) n: (r[n.name] as num).toDouble(),
          }),
      ]);

  /// Searches the bundled TKPI table by Indonesian name. Works offline.
  Future<List<TkpiFood>> searchTkpi(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return [for (final f in await _tkpi) if (f.name.toLowerCase().contains(q)) f];
  }

  /// The Food row for a TKPI entry, created on first use. Log it like any Food.
  Future<Food> tkpiFood(TkpiFood tkpi) async {
    final row = await (_db.select(_db.foods)
          ..where((f) => f.source.equalsValue(FoodSource.tkpi) & f.name.equals(tkpi.name)))
        .getSingleOrNull();
    if (row != null) return Food(row.id, row.name, row.source, nutrientsOf(row));
    return addFood(tkpi.name, FoodSource.tkpi, tkpi.per100g);
  }
}
