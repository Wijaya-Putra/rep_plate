import 'package:drift/drift.dart';

import '../database.dart';
import '../review/clock.dart';
import 'rest_timer.dart';
import 'tables.dart';

export '../database.dart' show WorkoutSet;
export 'tables.dart' show SetType;

/// A Workout with its Exercises in order. [duration] is null while it is in progress.
class Workout {
  const Workout(this.id, this.startedAt, this.duration, this.exercises,
      {this.caloriesBurntOverride, this.name = 'Workout'});
  final int id;
  final DateTime startedAt;
  final Duration? duration;
  final List<LoggedExercise> exercises;

  /// Typed Calories Burnt, or null when the app estimates it.
  final double? caloriesBurntOverride;

  /// The Routine's name at the start, or what the user typed. 'Workout' when there is none.
  final String name;
}

/// One Exercise in a Workout. [id] is the id for the add/remove/move/addSet operations.
class LoggedExercise {
  const LoggedExercise(this.id, this.exercise, this.sets);
  final int id;
  final Exercise exercise;
  final List<WorkoutSet> sets;
}

/// Live Workouts and past Workouts.
class WorkoutLog {
  WorkoutLog(this._db, this._changed, this._clock, this._rest);

  final AppDatabase _db;
  final void Function() _changed;
  final Clock _clock;
  final RestTimer _rest;

  /// Starts a Workout now. With [routineId], copies the Routine's name, Exercises and target Sets
  /// into it; the Workout then lives on its own. Returns its id.
  Future<int> startWorkout({int? routineId}) async {
    final id = await _db.transaction(() async {
      final name = routineId == null
          ? null
          : (await (_db.select(_db.routines)..where((r) => r.id.equals(routineId))).getSingle()).name;
      final id = await _db.into(_db.workouts).insert(WorkoutsCompanion.insert(startedAt: _clock.now(), name: Value(name)));
      if (routineId != null) {
        final exercises = await (_db.select(_db.routineExercises)
              ..where((e) => e.routineId.equals(routineId))
              ..orderBy([(e) => OrderingTerm(expression: e.position)]))
            .get();
        for (final e in exercises) {
          // The private inserts send no change notice: a listener's query would join this transaction.
          final logged = await _insertExercise(id, e.exerciseId);
          final sets = await (_db.select(_db.routineSets)
                ..where((s) => s.routineExerciseId.equals(e.id))
                ..orderBy([(s) => OrderingTerm(expression: s.id)]))
              .get();
          for (final s in sets) {
            await _insertSet(logged,
                type: s.type,
                weightKg: s.weightKg,
                reps: s.reps,
                durationSeconds: s.durationSeconds,
                distanceKm: s.distanceKm);
          }
        }
      }
      return id;
    });
    _changed();
    return id;
  }

  Future<void> renameWorkout(int id, String name) async {
    await (_db.update(_db.workouts)..where((w) => w.id.equals(id))).write(WorkoutsCompanion(name: Value(name)));
    _changed();
  }

  /// The Sets of [exerciseId] in the latest finished Workout that has Sets of it, in order. Empty if none.
  /// Set n of the new Workout shows previous Set n.
  Future<List<WorkoutSet>> previousSets(int exerciseId) async {
    final latest = await (_db.select(_db.workoutExercises).join([
      innerJoin(_db.workouts, _db.workouts.id.equalsExp(_db.workoutExercises.workoutId)),
      innerJoin(_db.workoutSets, _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id)),
    ])
          ..where(_db.workoutExercises.exerciseId.equals(exerciseId) & _db.workouts.durationSeconds.isNotNull())
          ..orderBy([OrderingTerm.desc(_db.workouts.startedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (latest == null) return [];
    return (_db.select(_db.workoutSets)
          ..where((s) => s.workoutExerciseId.equals(latest.readTable(_db.workoutExercises).id))
          ..orderBy([(s) => OrderingTerm(expression: s.id)]))
        .get();
  }

  /// The Workout in progress, if any.
  Future<Workout?> activeWorkout() async {
    final row = await (_db.select(_db.workouts)
          ..where((w) => w.durationSeconds.isNull())
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : workout(row.id);
  }

  /// Ends the Workout now and stores its duration. Removes the unticked Sets, or ticks them with [tickAll].
  Future<void> finishWorkout(int id, {bool tickAll = false}) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.workouts)..where((w) => w.id.equals(id))).getSingle();
      if (tickAll) {
        await (_db.update(_db.workoutSets)..where((s) => s.workoutExerciseId.isInQuery(_loggedIds(id))))
            .write(const WorkoutSetsCompanion(done: Value(true)));
      } else {
        await (_db.delete(_db.workoutSets)
              ..where((s) => s.workoutExerciseId.isInQuery(_loggedIds(id)) & s.done.equals(false)))
            .go();
      }
      await (_db.update(_db.workouts)..where((w) => w.id.equals(id))).write(
          WorkoutsCompanion(durationSeconds: Value(_clock.now().difference(row.startedAt).inSeconds)));
    });
    await _rest.skip();
    _changed();
  }

  /// Finished Workouts, newest first.
  Future<List<Workout>> pastWorkouts() async {
    final rows = await (_db.select(_db.workouts)
          ..where((w) => w.durationSeconds.isNotNull())
          ..orderBy([(w) => OrderingTerm.desc(w.startedAt)]))
        .get();
    return [for (final r in rows) await workout(r.id)];
  }

  Future<Workout> workout(int id) async {
    final row = await (_db.select(_db.workouts)..where((w) => w.id.equals(id))).getSingle();
    final exercises = await (_db.select(_db.workoutExercises).join(
            [innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.workoutExercises.exerciseId))])
          ..where(_db.workoutExercises.workoutId.equals(id))
          ..orderBy([OrderingTerm(expression: _db.workoutExercises.position)]))
        .get();
    return Workout(row.id, row.startedAt,
        row.durationSeconds == null ? null : Duration(seconds: row.durationSeconds!), [
      for (final r in exercises)
        LoggedExercise(
          r.readTable(_db.workoutExercises).id,
          r.readTable(_db.exercises),
          await (_db.select(_db.workoutSets)
                ..where((s) => s.workoutExerciseId.equals(r.readTable(_db.workoutExercises).id))
                ..orderBy([(s) => OrderingTerm(expression: s.id)]))
              .get(),
        ),
    ], caloriesBurntOverride: row.caloriesBurntOverride, name: row.name ?? 'Workout');
  }

  /// Adds [exerciseId] at the end of the Workout. Returns the logged Exercise id.
  Future<int> addExercise(int workoutId, int exerciseId) async {
    final id = await _insertExercise(workoutId, exerciseId);
    _changed();
    return id;
  }

  Future<int> _insertExercise(int workoutId, int exerciseId) async {
    final count = (await (_db.select(_db.workoutExercises)..where((e) => e.workoutId.equals(workoutId))).get())
        .length;
    return _db.into(_db.workoutExercises).insert(
        WorkoutExercisesCompanion.insert(workoutId: workoutId, exerciseId: exerciseId, position: count));
  }

  /// Removes the logged Exercise and its Sets.
  Future<void> removeExercise(int loggedExerciseId) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).getSingle();
      await (_db.delete(_db.workoutSets)..where((s) => s.workoutExerciseId.equals(loggedExerciseId))).go();
      await (_db.delete(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).go();
      await _renumber(row.workoutId, (ids) => ids);
    });
    _changed();
  }

  /// Moves the logged Exercise to [index] (0 first) in its Workout.
  Future<void> moveExercise(int loggedExerciseId, int index) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).getSingle();
      await _renumber(row.workoutId,
          (ids) => ids..remove(loggedExerciseId)..insert(index.clamp(0, ids.length), loggedExerciseId));
    });
    _changed();
  }

  /// Writes positions 0, 1, 2... in the order [reorder] returns.
  Future<void> _renumber(int workoutId, List<int> Function(List<int> ids) reorder) async {
    final rows = await (_db.select(_db.workoutExercises)
          ..where((e) => e.workoutId.equals(workoutId))
          ..orderBy([(e) => OrderingTerm(expression: e.position)]))
        .get();
    final ids = reorder([for (final r in rows) r.id]);
    for (final (i, id) in ids.indexed) {
      await (_db.update(_db.workoutExercises)..where((e) => e.id.equals(id)))
          .write(WorkoutExercisesCompanion(position: Value(i)));
    }
  }

  /// Adds a Set at the end of the logged Exercise. Returns the Set id.
  Future<int> addSet(int loggedExerciseId,
      {SetType type = SetType.normal, double? weightKg, int? reps, int? durationSeconds, double? distanceKm}) async {
    final id = await _insertSet(loggedExerciseId,
        type: type, weightKg: weightKg, reps: reps, durationSeconds: durationSeconds, distanceKm: distanceKm);
    _changed();
    return id;
  }

  Future<int> _insertSet(int loggedExerciseId,
      {required SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm}) {
    return _db.into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
          workoutExerciseId: loggedExerciseId,
          type: type,
          weightKg: Value(weightKg),
          reps: Value(reps),
          durationSeconds: Value(durationSeconds),
          distanceKm: Value(distanceKm),
        ));
  }

  /// Replaces the Set's type and fields (a null field is cleared).
  Future<void> updateSet(int setId,
      {required SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm}) async {
    await (_db.update(_db.workoutSets)..where((s) => s.id.equals(setId))).write(WorkoutSetsCompanion(
          type: Value(type),
          weightKg: Value(weightKg),
          reps: Value(reps),
          durationSeconds: Value(durationSeconds),
          distanceKm: Value(distanceKm),
        ));
    _changed();
  }

  Future<void> removeSet(int setId) async {
    await (_db.delete(_db.workoutSets)..where((s) => s.id.equals(setId))).go();
    _changed();
  }

  /// Corrects a past Workout's start time and duration.
  Future<void> editWorkout(int id, {required DateTime startedAt, required Duration duration}) async {
    await (_db.update(_db.workouts)..where((w) => w.id.equals(id))).write(
        WorkoutsCompanion(startedAt: Value(startedAt), durationSeconds: Value(duration.inSeconds)));
    _changed();
  }

  /// Types Calories Burnt (kcal) for the Workout. Null clears it back to the estimate.
  Future<void> setCaloriesBurnt(int id, double? kcal) async {
    await (_db.update(_db.workouts)..where((w) => w.id.equals(id)))
        .write(WorkoutsCompanion(caloriesBurntOverride: Value(kcal)));
    _changed();
  }

  /// The ids of the logged Exercises of a Workout, as a subquery.
  JoinedSelectStatement _loggedIds(int workoutId) => _db.selectOnly(_db.workoutExercises)
    ..addColumns([_db.workoutExercises.id])
    ..where(_db.workoutExercises.workoutId.equals(workoutId));

  /// Deletes a Workout (past or in progress) with its Exercises and Sets.
  Future<void> deleteWorkout(int id) async {
    final live = (await activeWorkout())?.id == id;
    await _db.transaction(() async {
      await (_db.delete(_db.workoutSets)..where((s) => s.workoutExerciseId.isInQuery(_loggedIds(id)))).go();
      await (_db.delete(_db.workoutExercises)..where((e) => e.workoutId.equals(id))).go();
      await (_db.delete(_db.workouts)..where((w) => w.id.equals(id))).go();
    });
    if (live) await _rest.skip();
    _changed();
  }

  Future<void> tickSet(int setId, {bool done = true}) async {
    await (_db.update(_db.workoutSets)..where((s) => s.id.equals(setId)))
        .write(WorkoutSetsCompanion(done: Value(done)));
    if (done) await _rest.start();
    _changed();
  }
}
