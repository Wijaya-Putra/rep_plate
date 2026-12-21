import 'package:drift/drift.dart';

import '../database.dart';
import '../dates.dart';
import '../nutrition/nutrition.dart';
import '../settings.dart';
import 'accuracy.dart';
import 'sugar.dart';
import 'tables.dart';

export 'accuracy.dart';
export 'sugar.dart';
export '../database.dart' show MealSlot;
export 'tables.dart' show defaultMealSlots;

const defaultQuickAddName = 'Quick add';

class FoodLogEntry {
  const FoodLogEntry(this.id, this.foodName, this.source, this.grams, this.at, this.slotId, this.per100g,
      {this.serving, this.foodId});
  final int id;

  /// Null when the Food was deleted.
  final int? foodId;
  final String foodName;
  final FoodSource source;
  final double grams;
  final DateTime at;
  final int slotId;

  /// Copy of the Food's values at log time.
  final Nutrients per100g;

  /// Eaten amount of [n], or null when N/A.
  double? amount(Nutrient n) => per100g[n] == null ? null : per100g[n]! * grams / 100;

  Nutrients get amounts => {for (final n in per100g.keys) n: amount(n)!};

  /// The Serving it was logged in; null when logged in grams.
  final EntryServingRow? serving;

  /// Calories typed by hand: no Food and no amount. It is stored as 100 g, so never show [grams].
  bool get isQuickAdd => source == FoodSource.quickAdd;

  Accuracy get accuracy => accuracyOf(source, weighed: serving?.weighed ?? true);

  /// "2 × 1 potong (50 g)", or "50 g".
  String get amountText => serving == null
      ? '${formatAmount(grams)} g'
      : '${formatAmount(serving!.count)} × ${serving!.name} (${formatAmount(grams)} g)';
}

/// One day of the Food tab: totals and entries grouped by Meal Slot.
class FoodDay {
  const FoodDay(this.day, this.totals, this.groups);
  final DateTime day;
  final Map<Nutrient, NutrientTotal> totals;

  /// Meal Slots in the user's order; only those with entries on this day.
  final List<(MealSlot, List<FoodLogEntry>)> groups;
}

/// A Food in Add food, with the amount that a one-tap add logs: its Usual portion, else the amount of its newest entry,
/// else its first Serving, else 100 g.
class FoodPick {
  const FoodPick(this.food, this.serving, {double? count, this.lastUsed}) : count = count ?? (serving == null ? 100 : 1);
  final Food food;

  /// Null: the amount is in grams.
  final Serving? serving;

  /// Number of Servings, or grams when [serving] is null.
  final double count;
  final DateTime? lastUsed;

  double get grams => count * (serving?.grams ?? 1);

  /// Null when N/A.
  double? get kcal {
    final per100 = food.per100g[Nutrient.energyKcal];
    return per100 == null ? null : per100 * grams / 100;
  }

  String get amountText => '${formatAmount(count)} ${serving == null ? 'g' : count == 1 ? 'serving' : 'servings'}';
}

/// A Skipped Meal Slot over a period, with the days it was skipped, oldest first.
typedef SkippedMealSlot = ({MealSlot slot, List<DateTime> days});

enum FoodPeriod { day, week, month }

/// Food Log Entries and the day view.
class FoodLog {
  FoodLog(this._db, this._changed, this._settings);

  final AppDatabase _db;
  final void Function() _changed;
  final Settings _settings;

  /// The skip that each added entry cleared, by entry id, so that [undoAdd] can bring it back. Not stored: Undo is
  /// only offered right after the add.
  final _clearedSkips = <int, ({DateTime day, int slot})>{};

  /// True after the first Food Log Entry: Home then stops its first-day view.
  Future<bool> hasEntries() async => (await (_db.select(_db.foodLogEntries)..limit(1)).get()).isNotEmpty;

  /// Logs [grams] of [food] and keeps a copy of its values.
  Future<int> log(Food food, {required double grams, required DateTime at, required int slot}) async {
    final id = await _insert(food, grams, at, slot);
    _changed();
    return id;
  }

  /// Logs every (Food, grams) of [items] at once and returns the entry ids.
  Future<List<int>> logAll(List<(Food, double)> items, {required DateTime at, required int slot}) =>
      logMade(() async => items, at: at, slot: slot);

  /// [logAll] for items that [make] creates in the same transaction. [make] must not notify.
  Future<List<int>> logMade(Future<List<(Food, double)>> Function() make,
      {required DateTime at, required int slot}) async {
    final ids = await _db.transaction(() async => [
          for (final (food, grams) in await make()) await _insert(food, grams, at, slot),
        ]);
    _changed();
    return ids;
  }

  /// The one place that puts an entry into a Meal Slot (besides [removeMealSlot]): adds [row], or writes it to the entry [id].
  /// It clears the skip of the Meal Slot on that day. Returns the entry id.
  /// No [_changed]: inside a transaction, a listener's query would run on the closed transaction.
  Future<int> _put(Insertable<FoodLogEntryRow> row, {int? id, required DateTime at, required int slot}) =>
      _db.transaction(() async {
        final cleared = await _clearSkip(at, slot) > 0;
        if (id == null) {
          final added = await _db.into(_db.foodLogEntries).insert(row);
          if (cleared) _clearedSkips[added] = (day: dateOnly(at), slot: slot);
          return added;
        }
        await (_db.update(_db.foodLogEntries)..where((e) => e.id.equals(id))).write(row);
        return id;
      });

  Future<int> _insert(Food food, double grams, DateTime at, int slot) => _put(at: at, slot: slot, RawValuesInsertable({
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

  /// Logs typed [totals], with no Food. Calories are required; an absent macro is N/A.
  Future<int> quickAdd(String name, Nutrients totals, {required DateTime at, required int slot}) async {
    final id = await _put(_quickAddRow(name, totals, at, slot), at: at, slot: slot);
    _changed();
    return id;
  }

  Future<void> updateQuickAdd(int id, String name, Nutrients totals, {required DateTime at, required int slot}) async {
    await _put(_quickAddRow(name, totals, at, slot), id: id, at: at, slot: slot);
    _changed();
  }

  /// 100 g, so the per-100 g columns hold the totals.
  Insertable<FoodLogEntryRow> _quickAddRow(String name, Nutrients totals, DateTime at, int slot) {
    if (totals[Nutrient.energyKcal] == null) throw ArgumentError.value(totals, 'totals', 'Calories are required');
    return RawValuesInsertable({
      ...FoodLogEntriesCompanion.insert(
        foodName: name.trim().isEmpty ? defaultQuickAddName : name.trim(),
        source: FoodSource.quickAdd,
        grams: 100,
        eatenAt: at,
        slot: slot,
      ).toColumns(true),
      ...nutrientColumns(totals),
    });
  }

  /// Logs [count] of [serving] of [food]; the Serving's weighed mark sets the Accuracy Level.
  Future<int> logServing(Food food, Serving serving,
      {required double count, required DateTime at, required int slot}) async {
    final id = await _db.transaction(() async {
      final id = await _insert(food, serving.grams * count, at, slot);
      await _db.into(_db.entryServings).insert(EntryServingsCompanion.insert(
          entryId: Value(id), name: serving.name, count: count, weighed: serving.weighed));
      return id;
    });
    _changed();
    return id;
  }

  /// Changes the amount, time or Meal Slot. The nutrition copy stays as logged.
  /// New grams replace the Serving: the user typed a weighed amount.
  Future<void> update(int id, {required double grams, required DateTime at, required int slot}) async {
    await _db.transaction(() async {
      final old = await (_db.select(_db.foodLogEntries)..where((e) => e.id.equals(id))).getSingle();
      if (old.grams != grams) {
        await (_db.delete(_db.entryServings)..where((s) => s.entryId.equals(id))).go();
      }
      await _put(FoodLogEntriesCompanion(grams: Value(grams), eatenAt: Value(at), slot: Value(slot)),
          id: id, at: at, slot: slot);
    });
    _changed();
  }

  /// Changes the number of Servings; grams follow. With [serving], the entry takes that Serving;
  /// without it, the entry must have one already, and it stays.
  Future<void> updateServingCount(int id,
      {required double count, required DateTime at, required int slot, Serving? serving}) async {
    if (!(count > 0)) throw ArgumentError.value(count, 'count', 'must be above 0');
    await _db.transaction(() async {
      final old = await (_db.select(_db.foodLogEntries)..where((e) => e.id.equals(id))).getSingle();
      final row = await (_db.select(_db.entryServings)..where((s) => s.entryId.equals(id))).getSingleOrNull();
      if (serving == null && (row == null || row.count <= 0)) throw StateError('Entry $id was not logged in Servings');
      final each = serving?.grams ?? old.grams / row!.count;
      await _db.into(_db.entryServings).insertOnConflictUpdate(EntryServingsCompanion.insert(
          entryId: Value(id),
          name: serving?.name ?? row!.name,
          count: count,
          weighed: serving?.weighed ?? row!.weighed));
      await _put(FoodLogEntriesCompanion(grams: Value(each * count), eatenAt: Value(at), slot: Value(slot)),
          id: id, at: at, slot: slot);
    });
    _changed();
  }

  /// Changes a Food. [usualGrams] replaces the Usual portion (null clears it). With [applyToPastEntries], its logged entries take the new name and values;
  /// without it, they keep the copy from log time. With [addSugarOn], its entries of that day that have no sugar
  /// value take the new one; the rest of their copy stays.
  Future<void> editFood(int foodId, String name, FoodSource source, Nutrients per100g,
      {required bool applyToPastEntries, double? usualGrams, DateTime? addSugarOn}) async {
    await _db.transaction(() async {
      await (_db.update(_db.foods)..where((f) => f.id.equals(foodId))).write(RawValuesInsertable({
        ...FoodsCompanion(name: Value(name), source: Value(source), usualGrams: Value(usualGrams)).toColumns(true),
        ...nutrientColumns(per100g),
      }));
      if (applyToPastEntries) {
        await (_db.update(_db.foodLogEntries)..where((e) => e.foodId.equals(foodId)))
            .write(RawValuesInsertable({
          ...FoodLogEntriesCompanion(foodName: Value(name), source: Value(source)).toColumns(true),
          ...nutrientColumns(per100g),
        }));
      }
      final sugar = per100g[Nutrient.sugarG];
      if (addSugarOn != null && sugar != null) await _fillSugar(addSugarOn, sugar, (e) => e.foodId.equals(foodId));
    });
    _changed();
  }

  /// Gives [per100g] grams of sugar to the entries of a deleted Food: those on the day of [entry] with its logged
  /// name and source, and no sugar value.
  Future<void> addSugarToEntries(FoodLogEntry entry, double per100g) async {
    await _fillSugar(entry.at, per100g,
        (e) => e.foodId.isNull() & e.foodName.equals(entry.foodName) & e.source.equalsValue(entry.source));
    _changed();
  }

  /// Only an N/A sugar value is filled, so no logged value changes.
  Future<void> _fillSugar(DateTime day, double sugarG, Expression<bool> Function($FoodLogEntriesTable e) of) =>
      (_db.update(_db.foodLogEntries)
            ..where((e) =>
                e.eatenAt.isBiggerOrEqualValue(DateTime(day.year, day.month, day.day)) &
                e.eatenAt.isSmallerThanValue(DateTime(day.year, day.month, day.day + 1)) &
                e.sugarG.isNull() &
                of(e)))
          .write(FoodLogEntriesCompanion(sugarG: Value(sugarG)));

  /// Deletes a Food with its Servings and takes it out of Saved Meals and Recipes.
  /// Past entries keep their copy of its name and values.
  Future<void> deleteFood(int foodId) async {
    await _db.transaction(() async {
      await (_db.update(_db.foodLogEntries)..where((e) => e.foodId.equals(foodId)))
          .write(const FoodLogEntriesCompanion(foodId: Value(null)));
      await (_db.delete(_db.servings)..where((s) => s.foodId.equals(foodId))).go();
      await (_db.delete(_db.savedMealItems)..where((i) => i.foodId.equals(foodId))).go();
      await (_db.delete(_db.recipeIngredients)
            ..where((i) => i.ingredientId.equals(foodId) | i.recipeId.equals(foodId)))
          .go();
      await (_db.delete(_db.recipes)..where((r) => r.foodId.equals(foodId))).go();
      await (_db.delete(_db.foods)..where((f) => f.id.equals(foodId))).go();
    });
    _changed();
  }

  /// Every Food by name, each with the amount that a one-tap add logs.
  Future<List<FoodPick>> foodPicks() async {
    final foods = await (_db.select(_db.foods)..orderBy([(f) => OrderingTerm.asc(f.name)])).get();
    final servings = await (_db.select(_db.servings)..orderBy([(s) => OrderingTerm.asc(s.name)])).get();
    final newest = await (_db.select(_db.foodLogEntries)
          ..where((_) => const CustomExpression('food_log_entries.id IN (SELECT id FROM (SELECT id, '
              'row_number() OVER (PARTITION BY food_id ORDER BY eaten_at DESC, id DESC) AS n '
              'FROM food_log_entries WHERE food_id IS NOT NULL) WHERE n = 1)')))
        .join([leftOuterJoin(_db.entryServings, _db.entryServings.entryId.equalsExp(_db.foodLogEntries.id))]).get();
    final lastOf = {for (final r in newest) r.readTable(_db.foodLogEntries).foodId!: _toEntry(r)};
    return [
      for (final f in foods)
        () {
          final food = Food(f.id, f.name, f.source, nutrientsOf(f), usualGrams: f.usualGrams);
          final own = servings.where((s) => s.foodId == f.id).map((s) => Serving(s.id, s.name, s.grams, s.weighed));
          final last = lastOf[f.id];
          if (f.usualGrams != null) return FoodPick(food, null, count: f.usualGrams, lastUsed: last?.at);
          if (last == null) return FoodPick(food, own.firstOrNull);
          // A Serving that was deleted or renamed since then is logged in grams.
          final serving = own.where((s) => s.name == last.serving?.name).firstOrNull;
          return FoodPick(food, serving, count: serving == null ? last.grams : last.serving!.count, lastUsed: last.at);
        }(),
    ];
  }

  /// Logs the amount of [pick] and returns the entry id. Undo it with [undoAdd].
  Future<int> logPick(FoodPick pick, {required DateTime at, required int slot}) => pick.serving == null
      ? log(pick.food, grams: pick.grams, at: at, slot: slot)
      : logServing(pick.food, pick.serving!, count: pick.count, at: at, slot: slot);

  Future<void> delete(int id) async {
    await _delete(id);
    _changed();
  }

  /// True when there was an entry [id].
  Future<bool> _delete(int id) => _db.transaction(() async {
        _clearedSkips.remove(id);
        await (_db.delete(_db.entryServings)..where((s) => s.entryId.equals(id))).go();
        return await (_db.delete(_db.foodLogEntries)..where((e) => e.id.equals(id))).go() > 0;
      });

  /// Takes back the adds of the entries [ids]. A skip that they cleared comes back when its Meal Slot is empty again.
  Future<void> undoAdd(List<int> ids) async {
    await _db.transaction(() async {
      for (final id in ids) {
        final skip = _clearedSkips[id];
        if (!await _delete(id) || skip == null) continue;
        final other = (await entries(skip.day)).where((e) => e.slotId == skip.slot).firstOrNull;
        if (other != null) {
          _clearedSkips[other.id] = skip; // Undo of the last one brings the skip back.
        } else if ((await mealSlots()).any((s) => s.id == skip.slot)) {
          await _markSkipped(skip.day, skip.slot);
        }
      }
    });
    _changed();
  }

  /// Marks the Meal Slot as skipped on [day]. Only an empty Meal Slot can be skipped.
  Future<void> skip(DateTime day, int slot) async {
    await _db.transaction(() async {
      if ((await entries(day)).any((e) => e.slotId == slot)) throw StateError('Meal Slot $slot has entries on $day');
      await _markSkipped(day, slot);
    });
    _changed();
  }

  Future<void> _markSkipped(DateTime day, int slot) => _db.into(_db.skippedMealSlots).insert(
      SkippedMealSlotsCompanion.insert(day: dateOnly(day), slot: slot),
      mode: InsertMode.insertOrIgnore);

  Future<void> undoSkip(DateTime day, int slot) async {
    await _clearSkip(day, slot);
    _changed();
  }

  /// Returns the number of skips cleared: 0 or 1.
  Future<int> _clearSkip(DateTime at, int slot) => (_db.delete(_db.skippedMealSlots)
        ..where((s) => s.day.equals(dateOnly(at)) & s.slot.equals(slot)))
      .go();

  /// Ids of the Meal Slots skipped on [day].
  Future<Set<int>> skippedOn(DateTime day) async {
    final rows = await (_db.select(_db.skippedMealSlots)..where((s) => s.day.equals(dateOnly(day)))).get();
    return {for (final r in rows) r.slot};
  }

  /// The Skipped Meal Slots from [start] up to, not including, [end], in the user's order.
  Future<List<SkippedMealSlot>> skippedIn(DateTime start, DateTime end) async {
    final rows = await (_db.select(_db.skippedMealSlots)
          ..where((s) => s.day.isBiggerOrEqualValue(start) & s.day.isSmallerThanValue(end))
          ..orderBy([(s) => OrderingTerm.asc(s.day)]))
        .get();
    return [
      for (final slot in await mealSlots())
        if (rows.any((r) => r.slot == slot.id)) (slot: slot, days: [for (final r in rows) if (r.slot == slot.id) r.day]),
    ];
  }

  /// Entries eaten on the calendar day of [day], in time order.
  Future<List<FoodLogEntry>> entries(DateTime day) =>
      _entriesIn(DateTime(day.year, day.month, day.day), DateTime(day.year, day.month, day.day + 1));

  /// When the last entry before [t] was eaten; null with none.
  Future<DateTime?> lastEatenBefore(DateTime t) async {
    final q = _db.select(_db.foodLogEntries)
      ..where((e) => e.eatenAt.isSmallerThanValue(t))
      ..orderBy([(e) => OrderingTerm.desc(e.eatenAt)])
      ..limit(1);
    return (await q.getSingleOrNull())?.eatenAt;
  }

  /// Days of [month] that have entries, newest first.
  Future<List<FoodDay>> month(DateTime month) async =>
      _days(await _entriesIn(DateTime(month.year, month.month), DateTime(month.year, month.month + 1)));

  /// The meals to copy from: the last 4 days with entries before [day], within 30 days, newest first.
  Future<List<FoodDay>> recentDays(DateTime day) async {
    final end = dateOnly(day);
    return (await _days(await _entriesIn(DateTime(end.year, end.month, end.day - 30), end))).take(4).toList();
  }

  Future<List<FoodDay>> _days(List<FoodLogEntry> all) async {
    final slots = await mealSlots();
    final byDay = <DateTime, List<FoodLogEntry>>{};
    for (final e in all) {
      byDay.putIfAbsent(dateOnly(e.at), () => []).add(e);
    }
    return [
      for (final d in byDay.keys.toList()..sort((a, b) => b.compareTo(a)))
        FoodDay(d, totalsOf(byDay[d]!.map((e) => e.amounts)), [
          for (final s in slots)
            if (byDay[d]!.any((e) => e.slotId == s.id)) (s, byDay[d]!.where((e) => e.slotId == s.id).toList()),
        ]),
    ];
  }

  Future<(DateTime, DateTime)> _range(FoodPeriod period, DateTime anchor) async {
    final d = dateOnly(anchor);
    final week = startOfWeek(d, (await _settings.read()).weekStartDay);
    return switch (period) {
      FoodPeriod.day => (d, DateTime(d.year, d.month, d.day + 1)),
      FoodPeriod.week => (week, DateTime(week.year, week.month, week.day + 7)),
      FoodPeriod.month => (DateTime(d.year, d.month), DateTime(d.year, d.month + 1)),
    };
  }

  /// How many entries in the period have N/A energy, so [kcalBySlot] left them out.
  Future<int> naEnergyCount(FoodPeriod period, DateTime anchor) async {
    final (start, end) = await _range(period, anchor);
    return (await _entriesIn(start, end)).where((e) => e.amount(Nutrient.energyKcal) == null).length;
  }

  /// Energy per Meal Slot over the day, week or month of [anchor], largest first.
  /// Entries with N/A energy add nothing, as in the day totals. Slots with no energy are left out.
  Future<List<(MealSlot, double)>> kcalBySlot(FoodPeriod period, DateTime anchor) async {
    final (start, end) = await _range(period, anchor);
    final entries = await _entriesIn(start, end);
    final result = [
      for (final s in await mealSlots())
        (s, entries.where((e) => e.slotId == s.id).fold(0.0, (t, e) => t + (e.amount(Nutrient.energyKcal) ?? 0))),
    ].where((e) => e.$2 > 0).toList();
    return result..sort((a, b) => b.$2.compareTo(a.$2)); // stable: ties keep slot order
  }

  /// Energy of each day of the day, week or month of [anchor], N/A left out.
  Future<List<(DateTime, double)>> kcalByDay(FoodPeriod period, DateTime anchor) async {
    final (start, end) = await _range(period, anchor);
    final entries = await _entriesIn(start, end);
    return [
      for (var d = start; d.isBefore(end); d = DateTime(d.year, d.month, d.day + 1))
        (d, entries.where((e) => dateOnly(e.at) == d).fold(0.0, (t, e) => t + (e.amount(Nutrient.energyKcal) ?? 0))),
    ];
  }

  /// Sugar of each day of the day, week or month of [anchor]; null for a day with no entry.
  Future<List<(DateTime, SugarTotal?)>> sugarByDay(FoodPeriod period, DateTime anchor) async {
    final (start, end) = await _range(period, anchor);
    final byDay = <DateTime, List<FoodLogEntry>>{};
    for (final e in await _entriesIn(start, end)) {
      byDay.putIfAbsent(dateOnly(e.at), () => []).add(e);
    }
    return [
      for (var d = start; d.isBefore(end); d = DateTime(d.year, d.month, d.day + 1))
        (d, byDay[d] == null ? null : sugarOf(byDay[d]!)),
    ];
  }

  Future<List<FoodLogEntry>> _entriesIn(DateTime start, DateTime end) async {
    final rows = await ((_db.select(_db.foodLogEntries)
          ..where((e) => e.eatenAt.isBiggerOrEqualValue(start) & e.eatenAt.isSmallerThanValue(end))
          ..orderBy([(e) => OrderingTerm.asc(e.eatenAt), (e) => OrderingTerm.asc(e.id)]))
        .join([
      leftOuterJoin(_db.entryServings, _db.entryServings.entryId.equalsExp(_db.foodLogEntries.id)),
    ])).get();
    return rows.map(_toEntry).toList();
  }

  FoodLogEntry _toEntry(TypedResult row) {
    final r = row.readTable(_db.foodLogEntries);
    return FoodLogEntry(r.id, r.foodName, r.source, r.grams, r.eatenAt, r.slot, nutrientsOf(r),
        serving: row.readTableOrNull(_db.entryServings), foodId: r.foodId);
  }

  SimpleSelectStatement<$FoodLogEntriesTable, FoodLogEntryRow> _dayQuery(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    return _db.select(_db.foodLogEntries)
      ..where((e) => e.eatenAt.isBiggerOrEqualValue(start) & e.eatenAt.isSmallerThanValue(end))
      ..orderBy([(e) => OrderingTerm.asc(e.eatenAt), (e) => OrderingTerm.asc(e.id)]);
  }

  /// Adds a copy of every entry of [from] to [to], with the same time, Meal Slot, values and Serving.
  Future<void> copyDay({required DateTime from, required DateTime to}) => _copy(_dayQuery(from), to);

  /// Like [copyDay], for the entries of one Meal Slot only; the copies go into [toSlot].
  Future<void> copyMeal(
          {required DateTime from, required int fromSlot, required DateTime to, required int toSlot}) =>
      _copy(_dayQuery(from)..where((e) => e.slot.equals(fromSlot)), to, slot: toSlot);

  Future<void> _copy(SimpleSelectStatement<$FoodLogEntriesTable, FoodLogEntryRow> query, DateTime to, {int? slot}) async {
    await _db.transaction(() async {
      for (final r in await query.get()) {
        final at = DateTime(to.year, to.month, to.day, r.eatenAt.hour, r.eatenAt.minute, r.eatenAt.second);
        final id = await _put(
            r.toCompanion(false).copyWith(id: const Value.absent(), slot: Value(slot ?? r.slot), eatenAt: Value(at)),
            at: at,
            slot: slot ?? r.slot);
        final s = await (_db.select(_db.entryServings)..where((s) => s.entryId.equals(r.id))).getSingleOrNull();
        if (s != null) await _db.into(_db.entryServings).insert(s.copyWith(entryId: id));
      }
    });
    _changed();
  }

  /// Totals of the day; N/A values are left out and counted.
  Future<Map<Nutrient, NutrientTotal>> dayTotals(DateTime day) async =>
      totalsOf((await entries(day)).map((e) => e.amounts));

  /// Sugar of the day, with the Foods that have no sugar value.
  Future<SugarTotal> sugarOn(DateTime day) async => sugarOf(await entries(day));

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

  /// Meal Slots in the user's order.
  Future<List<MealSlot>> mealSlots() =>
      (_db.select(_db.mealSlots)..orderBy([(s) => OrderingTerm.asc(s.position)])).get();

  /// Adds a Meal Slot at the end and returns its id.
  Future<int> addMealSlot(String name) async {
    final last = (await mealSlots()).lastOrNull?.position ?? -1;
    final id = await _db.into(_db.mealSlots).insert(MealSlotsCompanion.insert(name: name, position: last + 1));
    _changed();
    return id;
  }

  Future<void> renameMealSlot(int id, String name) async {
    await (_db.update(_db.mealSlots)..where((s) => s.id.equals(id))).write(MealSlotsCompanion(name: Value(name)));
    _changed();
  }

  /// Puts the Meal Slots in the order of [ids].
  Future<void> reorderMealSlots(List<int> ids) async {
    await _db.transaction(() async {
      for (final (i, id) in ids.indexed) {
        await (_db.update(_db.mealSlots)..where((s) => s.id.equals(id)))
            .write(MealSlotsCompanion(position: Value(i)));
      }
    });
    _changed();
  }

  Future<int> entryCount(int slotId) async {
    final n = countAll();
    final q = _db.selectOnly(_db.foodLogEntries)
      ..addColumns([n])
      ..where(_db.foodLogEntries.slot.equals(slotId));
    return (await q.getSingle()).read(n)!;
  }

  /// Removes a Meal Slot with its skips. Its entries move to [moveTo], which is required when it has entries.
  Future<void> removeMealSlot(int id, {int? moveTo}) async {
    final slots = await mealSlots();
    if (slots.length <= 1) throw ArgumentError('The last Meal Slot cannot be removed');
    if (moveTo == id || (moveTo != null && !slots.any((s) => s.id == moveTo))) {
      throw ArgumentError.value(moveTo, 'moveTo', 'Not another Meal Slot');
    }
    await _db.transaction(() async {
      if (moveTo == null) {
        if (await entryCount(id) > 0) throw ArgumentError.notNull('moveTo');
      } else {
        // All entries at once, so not one by one through [_put].
        final moved = await (_db.select(_db.foodLogEntries)..where((e) => e.slot.equals(id))).get();
        for (final day in {for (final e in moved) dateOnly(e.eatenAt)}) {
          await _clearSkip(day, moveTo);
        }
        await (_db.update(_db.foodLogEntries)..where((e) => e.slot.equals(id)))
            .write(FoodLogEntriesCompanion(slot: Value(moveTo)));
      }
      await (_db.delete(_db.skippedMealSlots)..where((s) => s.slot.equals(id))).go();
      await (_db.delete(_db.mealSlots)..where((s) => s.id.equals(id))).go();
    });
    _changed();
  }
}

/// Creates the default Meal Slots on a database that has none.
Future<void> seedMealSlots(AppDatabase db) async {
  if (await db.select(db.mealSlots).get().then((s) => s.isNotEmpty)) return;
  await db.batch((b) => b.insertAll(db.mealSlots, [
        for (final (i, name) in defaultMealSlots.indexed)
          MealSlotsCompanion.insert(id: Value(i), name: name, position: i),
      ]));
}
