import 'package:drift/drift.dart';

import '../database.dart';
import '../nutrition/nutrition.dart';
import 'accuracy.dart';
import 'tables.dart';

export 'accuracy.dart';
export 'tables.dart' show MealSlot;

class FoodLogEntry {
  const FoodLogEntry(this.id, this.foodName, this.source, this.grams, this.at, this.slot, this.per100g,
      {this.serving});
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

  /// The Serving it was logged in; null when logged in grams.
  final EntryServingRow? serving;

  Accuracy get accuracy => accuracyOf(source, weighed: serving?.weighed ?? true);

  /// "2 × 1 potong (50 g)", or "50 g".
  String get amountText => serving == null
      ? '${formatAmount(grams)} g'
      : '${formatAmount(serving!.count)} × ${serving!.name} (${formatAmount(grams)} g)';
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

  /// Logs [count] of [serving] of [food]; the Serving's weighed mark sets the Accuracy Level.
  Future<int> logServing(Food food, Serving serving,
      {required double count, required DateTime at, required MealSlot slot}) async {
    final id = await _db.transaction(() async {
      final id = await log(food, grams: serving.grams * count, at: at, slot: slot);
      await _db.into(_db.entryServings).insert(EntryServingsCompanion.insert(
          entryId: Value(id), name: serving.name, count: count, weighed: serving.weighed));
      return id;
    });
    _changed();
    return id;
  }

  /// Changes the amount, time or Meal Slot. The nutrition copy stays as logged.
  /// New grams replace the Serving: the user typed a weighed amount.
  Future<void> update(int id, {required double grams, required DateTime at, required MealSlot slot}) async {
    await _db.transaction(() async {
      final old = await (_db.select(_db.foodLogEntries)..where((e) => e.id.equals(id))).getSingle();
      if (old.grams != grams) {
        await (_db.delete(_db.entryServings)..where((s) => s.entryId.equals(id))).go();
      }
      await (_db.update(_db.foodLogEntries)..where((e) => e.id.equals(id)))
          .write(FoodLogEntriesCompanion(grams: Value(grams), eatenAt: Value(at), slot: Value(slot)));
    });
    _changed();
  }

  Future<void> delete(int id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.entryServings)..where((s) => s.entryId.equals(id))).go();
      await (_db.delete(_db.foodLogEntries)..where((e) => e.id.equals(id))).go();
    });
    _changed();
  }

  /// Entries eaten on the calendar day of [day], in time order.
  Future<List<FoodLogEntry>> entries(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    final rows = await ((_db.select(_db.foodLogEntries)
              ..where((e) => e.eatenAt.isBiggerOrEqualValue(start) & e.eatenAt.isSmallerThanValue(end))
              ..orderBy([(e) => OrderingTerm.asc(e.eatenAt), (e) => OrderingTerm.asc(e.id)]))
            .join([
      leftOuterJoin(_db.entryServings, _db.entryServings.entryId.equalsExp(_db.foodLogEntries.id)),
    ])).get();
    return rows.map((row) {
      final r = row.readTable(_db.foodLogEntries);
      return FoodLogEntry(r.id, r.foodName, r.source, r.grams, r.eatenAt, r.slot, nutrientsOf(r),
          serving: row.readTableOrNull(_db.entryServings));
    }).toList();
  }

  /// Totals of the day; N/A values are left out and counted.
  Future<Map<Nutrient, NutrientTotal>> dayTotals(DateTime day) async =>
      totalsOf((await entries(day)).map((e) => e.amounts));

  /// "1,850 kcal · 88 % from High-accuracy entries". Entries with N/A energy count for neither side.
  Future<String> dayLine(DateTime day) async {
    final list = await entries(day);
    final kcal = list.fold(0.0, (s, e) => s + (e.amount(Nutrient.energyKcal) ?? 0));
    if (kcal == 0) return '0 kcal';
    final high = list
        .where((e) => e.accuracy.level == AccuracyLevel.high)
        .fold(0.0, (s, e) => s + (e.amount(Nutrient.energyKcal) ?? 0));
    return '${formatAmount(kcal)} kcal · ${(high / kcal * 100).round()} % from High-accuracy entries';
  }
}
