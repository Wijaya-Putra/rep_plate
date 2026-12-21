import 'package:drift/drift.dart';

import '../database.dart';
import '../dates.dart';
import '../nutrition/nutrients.dart';
import '../training/rest_timer.dart';

/// What the user can delete. The profile, Goal, targets, Meal Slots and Exercises are never deleted.
enum DeleteCategory {
  /// Food Log Entries and Skipped Meal Slots.
  foodEntries,
  workouts,
  weightEntries,
  routines,

  /// Foods the user added (not the built-in TKPI ones) and all Saved Meals.
  foodsAndMeals,
}

/// Inclusive days. Only Food entries, Workouts and Weight Entries have dates; other categories ignore it.
typedef DeleteRange = ({DateTime from, DateTime to});

class DataDeletion {
  DataDeletion(this._db, this._changed, this._rest);

  final AppDatabase _db;
  final void Function() _changed;
  final RestTimer _rest;

  Future<void> deleteAll() => delete(DeleteCategory.values.toSet());

  /// Tests a date column against [range]; true for every date without a range.
  Expression<bool> Function(Expression<DateTime>) _within(DeleteRange? range) {
    if (range != null && dateOnly(range.from).isAfter(dateOnly(range.to))) {
      throw ArgumentError.value(range, 'range', 'from must not be after to');
    }
    final start = range == null ? null : dateOnly(range.from);
    // Next midnight, built from the calendar day so a daylight-saving day is not 23 or 25 hours.
    final end = range == null ? null : DateTime(range.to.year, range.to.month, range.to.day + 1);
    return (column) =>
        start == null ? const Constant(true) : column.isBiggerOrEqualValue(start) & column.isSmallerThanValue(end!);
  }

  Expression<bool> get _mine => _db.foods.source.equalsValue(FoodSource.tkpi).not();

  /// How many records [delete] removes for each category.
  Future<Map<DeleteCategory, int>> count(Set<DeleteCategory> categories, {DeleteRange? range}) async {
    final within = _within(range);
    Future<int> rows(TableInfo t, [Expression<bool> where = const Constant(true)]) async {
      final n = countAll();
      final q = _db.selectOnly(t)
        ..addColumns([n])
        ..where(where);
      return (await q.getSingle()).read(n)!;
    }

    return {
      for (final c in categories)
        c: switch (c) {
          DeleteCategory.foodEntries => await rows(_db.foodLogEntries, within(_db.foodLogEntries.eatenAt)) +
              await rows(_db.skippedMealSlots, within(_db.skippedMealSlots.day)),
          DeleteCategory.workouts => await rows(_db.workouts, within(_db.workouts.startedAt)),
          DeleteCategory.weightEntries => await rows(_db.weightEntries, within(_db.weightEntries.date)),
          DeleteCategory.routines => await rows(_db.routines),
          DeleteCategory.foodsAndMeals => await rows(_db.foods, _mine) + await rows(_db.savedMeals),
        },
    };
  }

  /// Deletes in one transaction, children before parents. Listeners are told once.
  Future<void> delete(Set<DeleteCategory> categories, {DeleteRange? range}) async {
    if (categories.isEmpty) return;
    final within = _within(range);

    Future<int> activeCount() async =>
        categories.contains(DeleteCategory.workouts)
            ? (await (_db.select(_db.workouts)..where((w) => w.durationSeconds.isNull())).get()).length
            : 0;
    final hadActive = await activeCount() > 0;

    await _db.transaction(() async {
      if (categories.contains(DeleteCategory.foodEntries)) {
        final ids = _db.selectOnly(_db.foodLogEntries)
          ..addColumns([_db.foodLogEntries.id])
          ..where(within(_db.foodLogEntries.eatenAt));
        await (_db.delete(_db.entryServings)..where((s) => s.entryId.isInQuery(ids))).go();
        await (_db.delete(_db.foodLogEntries)..where((e) => within(e.eatenAt))).go();
        await (_db.delete(_db.skippedMealSlots)..where((s) => within(s.day))).go();
      }
      if (categories.contains(DeleteCategory.workouts)) {
        final workouts = _db.selectOnly(_db.workouts)
          ..addColumns([_db.workouts.id])
          ..where(within(_db.workouts.startedAt));
        final exercises = _db.selectOnly(_db.workoutExercises)
          ..addColumns([_db.workoutExercises.id])
          ..where(_db.workoutExercises.workoutId.isInQuery(workouts));
        await (_db.delete(_db.workoutSets)..where((s) => s.workoutExerciseId.isInQuery(exercises))).go();
        await (_db.delete(_db.workoutExercises)..where((e) => e.workoutId.isInQuery(workouts))).go();
        await (_db.delete(_db.workouts)..where((w) => within(w.startedAt))).go();
      }
      if (categories.contains(DeleteCategory.weightEntries)) {
        await (_db.delete(_db.weightEntries)..where((w) => within(w.date))).go();
      }
      if (categories.contains(DeleteCategory.routines)) {
        await _db.delete(_db.routineSets).go();
        await _db.delete(_db.routineExercises).go();
        await _db.delete(_db.routines).go();
      }
      if (categories.contains(DeleteCategory.foodsAndMeals)) {
        await _db.delete(_db.savedMealItems).go();
        await _db.delete(_db.savedMeals).go();
        final mine = _db.selectOnly(_db.foods)
          ..addColumns([_db.foods.id])
          ..where(_mine);
        // Entries keep their name and nutrient copy; only the link goes.
        await (_db.update(_db.foodLogEntries)..where((e) => e.foodId.isInQuery(mine)))
            .write(const FoodLogEntriesCompanion(foodId: Value(null)));
        await (_db.delete(_db.servings)..where((s) => s.foodId.isInQuery(mine))).go();
        await (_db.delete(_db.recipeIngredients)
              ..where((r) => r.recipeId.isInQuery(mine) | r.ingredientId.isInQuery(mine)))
            .go();
        await (_db.delete(_db.recipes)..where((r) => r.foodId.isInQuery(mine))).go();
        await (_db.delete(_db.foods)..where((_) => _mine)).go();
      }
    });
    // A deleted Workout in progress must not leave its rest timer running.
    if (hadActive && await activeCount() == 0) await _rest.skip();
    _changed();
  }
}
