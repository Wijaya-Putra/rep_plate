import 'package:drift/drift.dart';

import '../database.dart';
import '../nutrition/nutrition.dart';
import 'tables.dart';

export 'tables.dart' show MealSlot;

class FoodLogEntry {
  const FoodLogEntry(this.id, this.foodName, this.source, this.grams, this.at, this.slot, this.per100g);
  final int id;
  final String foodName;
  final FoodSource source;
  final double grams;
  final DateTime at;
  final MealSlot slot;

  /// Copy of the Food's values at log time.
  final Nutrients per100g;

  /// Eaten amount of [n], or null when N/A.
  double? amount(Nutrient n) => per100g[n] == null ? null : per100g[n]! * grams / 100;

  Nutrients get amounts => {for (final n in per100g.keys) n: amount(n)!};
}

/// Food Log Entries and the day view.
class FoodLog {
  FoodLog(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  /// Logs [grams] of [food] and keeps a copy of its values.
  Future<int> log(Food food, {required double grams, required DateTime at, required MealSlot slot}) async {
    final id = await _db.into(_db.foodLogEntries).insert(RawValuesInsertable({
      ...FoodLogEntriesCompanion.insert(
        foodId: Value(food.id),
        foodName: food.name,
        source: food.source,
        grams: grams,
        eatenAt: at,
        slot: slot,
      ).toColumns(true),
      ...nutrientColumns(food.per100g),
    }));
    _changed();
    return id;
  }

  /// Changes the amount, time or Meal Slot. The nutrition copy stays as logged.
  Future<void> update(int id, {required double grams, required DateTime at, required MealSlot slot}) async {
    await (_db.update(_db.foodLogEntries)..where((e) => e.id.equals(id)))
        .write(FoodLogEntriesCompanion(grams: Value(grams), eatenAt: Value(at), slot: Value(slot)));
    _changed();
  }

  /// Changes a Food. With [applyToPastEntries], its logged entries take the new name and values;
  /// without it, they keep the copy from log time.
  Future<void> editFood(int foodId, String name, FoodSource source, Nutrients per100g,
      {required bool applyToPastEntries}) async {
    await _db.transaction(() async {
      await (_db.update(_db.foods)..where((f) => f.id.equals(foodId))).write(RawValuesInsertable({
        ...FoodsCompanion(name: Value(name), source: Value(source)).toColumns(true),
        ...nutrientColumns(per100g),
      }));
      if (applyToPastEntries) {
        await (_db.update(_db.foodLogEntries)..where((e) => e.foodId.equals(foodId)))
            .write(RawValuesInsertable({
          ...FoodLogEntriesCompanion(foodName: Value(name), source: Value(source)).toColumns(true),
          ...nutrientColumns(per100g),
        }));
      }
    });
    _changed();
  }

  /// Foods of the most recently eaten entries, newest first, each once.
  Future<List<Food>> recentFoods({int limit = 10}) async {
    final latest = _db.foodLogEntries.eatenAt.max();
    final rows = await (_db.select(_db.foods).join([
      innerJoin(_db.foodLogEntries, _db.foodLogEntries.foodId.equalsExp(_db.foods.id)),
    ])
          ..groupBy([_db.foods.id])
          ..addColumns([latest])
          ..orderBy([OrderingTerm.desc(latest)])
          ..limit(limit))
        .get();
    return [
      for (final r in rows.map((r) => r.readTable(_db.foods))) Food(r.id, r.name, r.source, nutrientsOf(r)),
    ];
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.foodLogEntries)..where((e) => e.id.equals(id))).go();
    _changed();
  }

  /// Entries eaten on the calendar day of [day], in time order.
  Future<List<FoodLogEntry>> entries(DateTime day) async {
    return [
      for (final r in await _rowsOf(day))
        FoodLogEntry(r.id, r.foodName, r.source, r.grams, r.eatenAt, r.slot, nutrientsOf(r)),
    ];
  }

  Future<List<FoodLogEntryRow>> _rowsOf(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    return (_db.select(_db.foodLogEntries)
          ..where((e) => e.eatenAt.isBiggerOrEqualValue(start) & e.eatenAt.isSmallerThanValue(end))
          ..orderBy([(e) => OrderingTerm.asc(e.eatenAt), (e) => OrderingTerm.asc(e.id)]))
        .get();
  }

  /// Adds a copy of every entry of [from] to [to], with the same time, Meal Slot and values.
  Future<void> copyDay({required DateTime from, required DateTime to}) async {
    final rows = await _rowsOf(from);
    await _db.batch((b) => b.insertAll(_db.foodLogEntries, [
          for (final r in rows)
            r.toCompanion(false).copyWith(
                id: const Value.absent(),
                eatenAt: Value(DateTime(to.year, to.month, to.day, r.eatenAt.hour, r.eatenAt.minute,
                    r.eatenAt.second))),
        ]));
    _changed();
  }

  /// Totals of the day; N/A values are left out and counted.
  Future<Map<Nutrient, NutrientTotal>> dayTotals(DateTime day) async =>
      totalsOf((await entries(day)).map((e) => e.amounts));}
