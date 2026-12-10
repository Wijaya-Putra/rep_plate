import 'package:drift/drift.dart';

import '../database.dart';
import 'nutrients.dart';

export 'nutrients.dart';

class Food {
  const Food(this.id, this.name, this.source, this.per100g);
  final int id;
  final String name;
  final FoodSource source;
  final Nutrients per100g;
}

/// Foods and their per-100 g values.
class Nutrition {
  Nutrition(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  /// Creates a Food. A nutrient absent from [per100g] is stored as N/A.
  Future<Food> addFood(String name, FoodSource source, Nutrients per100g) async {
    final id = await _db.into(_db.foods).insert(RawValuesInsertable({
      ...FoodsCompanion.insert(name: name, source: source).toColumns(true),
      ...nutrientColumns(per100g),
    }));
    _changed();
    return Food(id, name, source, Map.of(per100g));
  }

  Future<List<Food>> foods() async {
    final rows = await (_db.select(_db.foods)..orderBy([(f) => OrderingTerm.asc(f.name)])).get();
    return [for (final r in rows) Food(r.id, r.name, r.source, nutrientsOf(r))];
  }
}
