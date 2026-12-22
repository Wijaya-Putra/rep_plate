import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../database.dart';
import 'tables.dart';

export '../database.dart' show Exercise, RoutineSet;

/// The fixed set of icons a Routine can have. The first is the default.
enum RoutineIcon {
  dumbbell(LucideIcons.dumbbell),
  flame(LucideIcons.flame),
  heart(LucideIcons.heart),
  zap(LucideIcons.zap),
  trophy(LucideIcons.trophy),
  target(LucideIcons.target),
  timer(LucideIcons.timer),
  bike(LucideIcons.bike),
  mountain(LucideIcons.mountain),
  footprints(LucideIcons.footprints),
  activity(LucideIcons.activity),
  star(LucideIcons.star);

  const RoutineIcon(this.icon);
  final IconData icon;

  static RoutineIcon named(String name) => values.firstWhere((i) => i.name == name, orElse: () => dumbbell);
}

/// A Routine with its Exercises and target Sets in order.
class Routine {
  const Routine(this.id, this.name, this.icon, this.exercises);
  final int id;
  final String name;
  final RoutineIcon icon;
  final List<RoutineExerciseItem> exercises;
}

/// One Exercise in a Routine. [id] is the id for the other Routine operations.
class RoutineExerciseItem {
  const RoutineExerciseItem(this.id, this.exercise, this.sets);
  final int id;
  final Exercise exercise;
  final List<RoutineSet> sets;
}

/// A target Set as the Routine editor holds it, before Save.
class RoutineSetDraft {
  RoutineSetDraft({this.type = SetType.normal, this.weightKg, this.reps, this.maxReps, this.durationSeconds, this.distanceKm});
  SetType type;
  double? weightKg;
  /// Min reps.
  int? reps;
  /// Null means [reps] is a fixed number.
  int? maxReps;
  int? durationSeconds;
  double? distanceKm;

  /// Typed text that is not a time; [durationSeconds] then keeps the last good one. It blocks Save.
  String? badTime;

  /// A Max reps needs a Min reps that is not above it.
  bool get rangeIsValid => maxReps == null || (reps != null && maxReps! >= reps!);
}

/// An Exercise of a Routine as the editor holds it. [rest] is a newly picked rest time (zero is off);
/// null keeps the one the Exercise has.
class RoutineExerciseDraft {
  RoutineExerciseDraft(this.exercise, [List<RoutineSetDraft>? sets]) : sets = sets ?? [];

  RoutineExerciseDraft.of(RoutineExerciseItem item)
      : this(item.exercise, [
          for (final s in item.sets)
            RoutineSetDraft(
                type: s.type,
                weightKg: s.weightKg,
                reps: s.reps,
                maxReps: s.maxReps,
                durationSeconds: s.durationSeconds,
                distanceKm: s.distanceKm),
        ]);

  final Exercise exercise;
  final List<RoutineSetDraft> sets;
  Duration? rest;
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

  /// Replaces the name, icon, Exercises and target Sets of a Routine, and remembers the picked rest times.
  Future<void> save(int id,
      {required String name, RoutineIcon icon = RoutineIcon.dumbbell, required List<RoutineExerciseDraft> exercises}) async {
    if (exercises.any((e) => e.sets.any((s) => !s.rangeIsValid))) {
      throw ArgumentError('Max reps must be at least Min reps');
    }
    await _db.transaction(() async {
      await (_db.update(_db.routines)..where((r) => r.id.equals(id)))
          .write(RoutinesCompanion(name: Value(name), icon: Value(icon.name)));
      await _deleteExercises(id);
      await _insertExercises(id, exercises);
    });
    _changed();
  }

  /// Adds a copy of the Routine at the end of the list. Returns its id.
  Future<int> duplicate(int id) async {
    final copy = await _db.transaction(() async {
      final from = await routine(id);
      final count = (await _db.select(_db.routines).get()).length;
      final copy = await _db
          .into(_db.routines)
          .insert(RoutinesCompanion.insert(name: '${from.name} copy', position: count, icon: Value(from.icon.name)));
      await _insertExercises(copy, [for (final e in from.exercises) RoutineExerciseDraft.of(e)]);
      return copy;
    });
    _changed();
    return copy;
  }

  Future<void> _insertExercises(int routineId, List<RoutineExerciseDraft> exercises) async {
    for (final (i, e) in exercises.indexed) {
      final item = await _db.into(_db.routineExercises).insert(
          RoutineExercisesCompanion.insert(routineId: routineId, exerciseId: e.exercise.id, position: i));
      for (final s in e.sets) {
        await _insertSet(item,
            type: s.type,
            weightKg: s.weightKg,
            reps: s.reps,
            maxReps: s.maxReps,
            durationSeconds: s.durationSeconds,
            distanceKm: s.distanceKm);
      }
      if (e.rest case final rest?) {
        await (_db.update(_db.exercises)..where((x) => x.id.equals(e.exercise.id)))
            .write(ExercisesCompanion(restSeconds: Value(rest.inSeconds)));
      }
    }
  }

  Future<void> _deleteExercises(int routineId) async {
    final items = _db.selectOnly(_db.routineExercises)
      ..addColumns([_db.routineExercises.id])
      ..where(_db.routineExercises.routineId.equals(routineId));
    await (_db.delete(_db.routineSets)..where((s) => s.routineExerciseId.isInQuery(items))).go();
    await (_db.delete(_db.routineExercises)..where((e) => e.routineId.equals(routineId))).go();
  }

  /// Deletes the Routine with its Exercises and Sets. Past Workouts stay.
  Future<void> delete(int id) async {
    await _db.transaction(() async {
      await _deleteExercises(id);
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
    return Routine(row.id, row.name, RoutineIcon.named(row.icon), [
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
      {SetType type = SetType.normal, double? weightKg, int? reps, int? maxReps, int? durationSeconds, double? distanceKm}) async {
    final id = await _insertSet(itemId,
        type: type, weightKg: weightKg, reps: reps, maxReps: maxReps, durationSeconds: durationSeconds, distanceKm: distanceKm);
    _changed();
    return id;
  }

  Future<int> _insertSet(int itemId,
          {required SetType type, double? weightKg, int? reps, int? maxReps, int? durationSeconds, double? distanceKm}) =>
      _db.into(_db.routineSets).insert(RoutineSetsCompanion.insert(
            routineExerciseId: itemId,
            type: type,
            weightKg: Value(weightKg),
            reps: Value(reps),
            maxReps: Value(maxReps),
            durationSeconds: Value(durationSeconds),
            distanceKm: Value(distanceKm),
          ));
}
