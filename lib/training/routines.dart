import 'package:drift/drift.dart';

import '../database.dart';
import 'tables.dart';

export '../database.dart' show Exercise, RoutineSet;

/// A Routine with its Exercises and target Sets in order.
class Routine {
  const Routine(this.id, this.name, this.exercises);
  final int id;
  final String name;
  final List<RoutineExerciseItem> exercises;
}

/// One Exercise in a Routine. [id] is the id for the other Routine operations.
class RoutineExerciseItem {
  const RoutineExerciseItem(this.id, this.exercise, this.sets);
  final int id;
  final Exercise exercise;
  final List<RoutineSet> sets;
}

/// Saved plans. A Workout started from a Routine is a copy: see `WorkoutLog.startWorkout`.
class Routines {
  Routines(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  /// Adds a Routine at the end of the list. Returns its id.
  Future<int> create(String name) async {
    final count = (await _db.select(_db.routines).get()).length;
    final id = await _db.into(_db.routines).insert(RoutinesCompanion.insert(name: name, position: count));
    _changed();
    return id;
  }

  Future<void> rename(int id, String name) async {
    await (_db.update(_db.routines)..where((r) => r.id.equals(id))).write(RoutinesCompanion(name: Value(name)));
    _changed();
  }

  /// Deletes the Routine with its Exercises and Sets. Past Workouts stay.
  Future<void> delete(int id) async {
    await _db.transaction(() async {
      final items = _db.selectOnly(_db.routineExercises)
        ..addColumns([_db.routineExercises.id])
        ..where(_db.routineExercises.routineId.equals(id));
      await (_db.delete(_db.routineSets)..where((s) => s.routineExerciseId.isInQuery(items))).go();
      await (_db.delete(_db.routineExercises)..where((e) => e.routineId.equals(id))).go();
      await (_db.delete(_db.routines)..where((r) => r.id.equals(id))).go();
    });
    _changed();
  }

  /// Moves the Routine to [index] (0 first) in the list.
  Future<void> move(int id, int index) async {
    await _db.transaction(() async {
      final rows = await (_db.select(_db.routines)..orderBy([(r) => OrderingTerm(expression: r.position)])).get();
      final ids = [for (final r in rows) r.id]..remove(id);
      ids.insert(index.clamp(0, ids.length), id);
      for (final (i, rid) in ids.indexed) {
        await (_db.update(_db.routines)..where((r) => r.id.equals(rid))).write(RoutinesCompanion(position: Value(i)));
      }
    });
    _changed();
  }

  Future<List<Routine>> all() async {
    final rows = await (_db.select(_db.routines)..orderBy([(r) => OrderingTerm(expression: r.position)])).get();
    return [for (final r in rows) await routine(r.id)];
  }

  Future<Routine> routine(int id) async {
    final row = await (_db.select(_db.routines)..where((r) => r.id.equals(id))).getSingle();
    final items = await (_db.select(_db.routineExercises).join(
            [innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.routineExercises.exerciseId))])
          ..where(_db.routineExercises.routineId.equals(id))
          ..orderBy([OrderingTerm(expression: _db.routineExercises.position)]))
        .get();
    return Routine(row.id, row.name, [
      for (final r in items)
        RoutineExerciseItem(
          r.readTable(_db.routineExercises).id,
          r.readTable(_db.exercises),
          await (_db.select(_db.routineSets)
                ..where((s) => s.routineExerciseId.equals(r.readTable(_db.routineExercises).id))
                ..orderBy([(s) => OrderingTerm(expression: s.id)]))
              .get(),
        ),
    ]);
  }

  /// Adds [exerciseId] at the end of the Routine. Returns the item id.
  Future<int> addExercise(int routineId, int exerciseId) async {
    final count = (await (_db.select(_db.routineExercises)..where((e) => e.routineId.equals(routineId))).get()).length;
    final id = await _db.into(_db.routineExercises).insert(
        RoutineExercisesCompanion.insert(routineId: routineId, exerciseId: exerciseId, position: count));
    _changed();
    return id;
  }

  Future<void> removeExercise(int itemId) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.routineExercises)..where((e) => e.id.equals(itemId))).getSingle();
      await (_db.delete(_db.routineSets)..where((s) => s.routineExerciseId.equals(itemId))).go();
      await (_db.delete(_db.routineExercises)..where((e) => e.id.equals(itemId))).go();
      await _renumber(row.routineId, (ids) => ids);
    });
    _changed();
  }

  /// Moves the Exercise to [index] (0 first) in its Routine.
  Future<void> moveExercise(int itemId, int index) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.routineExercises)..where((e) => e.id.equals(itemId))).getSingle();
      await _renumber(row.routineId, (ids) => ids..remove(itemId)..insert(index.clamp(0, ids.length), itemId));
    });
    _changed();
  }

  Future<void> _renumber(int routineId, List<int> Function(List<int> ids) reorder) async {
    final rows = await (_db.select(_db.routineExercises)
          ..where((e) => e.routineId.equals(routineId))
          ..orderBy([(e) => OrderingTerm(expression: e.position)]))
        .get();
    for (final (i, id) in reorder([for (final r in rows) r.id]).indexed) {
      await (_db.update(_db.routineExercises)..where((e) => e.id.equals(id)))
          .write(RoutineExercisesCompanion(position: Value(i)));
    }
  }

  /// Adds a target Set at the end of the Exercise. Returns the Set id.
  Future<int> addSet(int itemId,
      {SetType type = SetType.normal, double? weightKg, int? reps, int? durationSeconds, double? distanceKm}) async {
    final id = await _db.into(_db.routineSets).insert(RoutineSetsCompanion.insert(
          routineExerciseId: itemId,
          type: type,
          weightKg: Value(weightKg),
          reps: Value(reps),
          durationSeconds: Value(durationSeconds),
          distanceKm: Value(distanceKm),
        ));
    _changed();
    return id;
  }

  /// Replaces a target Set's type and fields (a null field is cleared).
  Future<void> updateSet(int setId,
      {required SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm}) async {
    await (_db.update(_db.routineSets)..where((s) => s.id.equals(setId))).write(RoutineSetsCompanion(
          type: Value(type),
          weightKg: Value(weightKg),
          reps: Value(reps),
          durationSeconds: Value(durationSeconds),
          distanceKm: Value(distanceKm),
        ));
    _changed();
  }

  Future<void> removeSet(int setId) async {
    await (_db.delete(_db.routineSets)..where((s) => s.id.equals(setId))).go();
    _changed();
  }
}
