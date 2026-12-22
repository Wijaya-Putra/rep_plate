import 'dart:math';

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

  /// The letter of the Superset [group]: Supersets are A, B... from the top.
  String supersetLetter(int group) =>
      String.fromCharCode(65 + {for (final e in exercises) ?e.supersetGroup}.toList().indexOf(group));

  /// The last Exercise of the Superset of [e]: its rest time is the one that runs. [e] itself when alone.
  LoggedExercise lastOfSuperset(LoggedExercise e) =>
      e.supersetGroup == null ? e : exercises.lastWhere((o) => o.supersetGroup == e.supersetGroup);
}

/// One Exercise in a Workout. [id] is the id for the add/remove/move/addSet operations.
class LoggedExercise {
  const LoggedExercise(this.id, this.exercise, this.sets, {this.note, this.noteHint, this.oneOffRest, this.supersetGroup});
  final int id;
  final Exercise exercise;
  final List<WorkoutSet> sets;
  final String? note;

  /// Exercises of a Workout with the same number are one Superset. Null: not in one.
  final int? supersetGroup;

  /// In a Workout in progress: the note from the latest finished Workout that has one for this Exercise.
  final String? noteHint;
  /// A rest time for this Workout only; null when there is none.
  final Duration? oneOffRest;

  /// Rest time of this Exercise; zero is off, null uses the default.
  Duration? get rest => oneOffRest ?? _duration(exercise.restSeconds);
}

Duration? _duration(int? seconds) => seconds == null ? null : Duration(seconds: seconds);

/// The values of a Set, as the edit screen of a past Workout saves them.
typedef SetValues = ({SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm});

/// One Exercise of a saved past Workout. [id] is null for a new one.
typedef ExerciseValues = ({int? id, int exerciseId, List<SetValues> sets});

/// Live Workouts and past Workouts.
class WorkoutLog {
  WorkoutLog(this._db, this._changed, this._clock, this._rest);

  final AppDatabase _db;
  final void Function() _changed;
  final Clock _clock;
  final RestTimer _rest;

  /// The logged Exercise of the latest ticked Set, whose rest timer runs.
  int? _resting;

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
            // A Rep Range leaves the reps empty and shows the range as a hint.
            final ranged = s.maxReps != null;
            await _insertSet(logged,
                type: s.type,
                weightKg: s.weightKg,
                reps: ranged ? null : s.reps,
                targetMinReps: ranged ? s.reps : null,
                targetMaxReps: s.maxReps,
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

  /// Starts a Workout now with the name, Exercises, Sets and Supersets of [workoutId], all unticked.
  Future<int> repeatWorkout(int workoutId) async {
    final source = await workout(workoutId);
    final id = await _db.transaction(() async {
      final id = await _db
          .into(_db.workouts)
          .insert(WorkoutsCompanion.insert(startedAt: _clock.now(), name: Value(source.name)));
      for (final e in source.exercises) {
        final logged = await _insertExercise(id, e.exercise.id);
        await (_db.update(_db.workoutExercises)..where((x) => x.id.equals(logged)))
            .write(WorkoutExercisesCompanion(supersetGroup: Value(e.supersetGroup)));
        for (final s in e.sets) {
          await _insertSet(logged,
              type: s.type,
              weightKg: s.weightKg,
              reps: s.reps,
              durationSeconds: s.durationSeconds,
              distanceKm: s.distanceKm);
        }
      }
      return id;
    });
    _changed();
    return id;
  }

  /// A finished, empty Workout at noon of [day], for a day that has none. Returns its id.
  Future<int> logPastWorkout(DateTime day) async {
    final id = await _db.into(_db.workouts).insert(WorkoutsCompanion.insert(
        startedAt: DateTime(day.year, day.month, day.day, 12), durationSeconds: const Value(0)));
    _changed();
    return id;
  }

  /// Replaces a past Workout with what the edit screen shows. Exercises that are not in [exercises]
  /// are removed; the others keep their note and Superset. All saved Sets are ticked.
  Future<void> saveWorkout(int id,
      {required String name,
      required DateTime startedAt,
      required Duration duration,
      required List<ExerciseValues> exercises}) async {
    await _db.transaction(() async {
      await (_db.update(_db.workouts)..where((w) => w.id.equals(id))).write(WorkoutsCompanion(
          name: Value(name), startedAt: Value(startedAt), durationSeconds: Value(duration.inSeconds)));
      await (_db.delete(_db.workoutSets)..where((s) => s.workoutExerciseId.isInQuery(_loggedIds(id)))).go();
      final kept = [for (final e in exercises) ?e.id];
      await (_db.delete(_db.workoutExercises)..where((e) => e.workoutId.equals(id) & e.id.isNotIn(kept))).go();
      for (final (position, e) in exercises.indexed) {
        final logged = e.id ?? await _insertExercise(id, e.exerciseId);
        await (_db.update(_db.workoutExercises)..where((x) => x.id.equals(logged)))
            .write(WorkoutExercisesCompanion(position: Value(position)));
        for (final s in e.sets) {
          await _db.into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
              workoutExerciseId: logged,
              type: s.type,
              weightKg: Value(s.weightKg),
              reps: Value(s.reps),
              durationSeconds: Value(s.durationSeconds),
              distanceKm: Value(s.distanceKm),
              done: const Value(true)));
        }
      }
      await _dissolveLone(id);
    });
    _changed();
  }

  Future<void> renameWorkout(int id, String name) async {
    await (_db.update(_db.workouts)..where((w) => w.id.equals(id))).write(WorkoutsCompanion(name: Value(name)));
    _changed();
  }

  /// The Sets of [exerciseId] in the latest finished Workout that has Sets of it, in order. Empty if none.
  /// Set n of the new Workout shows previous Set n. The Workout that has the item [loggedId] is left out:
  /// it is never its own previous one, also after it is finished.
  Future<List<WorkoutSet>> previousSets(int exerciseId, {int? loggedId}) async {
    // Finished means not in progress. A stored duration is not required: an old Workout can lack one.
    final active = await activeWorkout();
    final latest = await (_db.select(_db.workoutExercises).join([
      innerJoin(_db.workouts, _db.workouts.id.equalsExp(_db.workoutExercises.workoutId)),
      innerJoin(_db.workoutSets, _db.workoutSets.workoutExerciseId.equalsExp(_db.workoutExercises.id)),
    ])
          ..where(_db.workoutExercises.exerciseId.equals(exerciseId) &
              _db.workouts.id.equals(active?.id ?? -1).not() &
              _db.workouts.id
                  .isInQuery(_db.selectOnly(_db.workoutExercises)
                    ..addColumns([_db.workoutExercises.workoutId])
                    ..where(_db.workoutExercises.id.equals(loggedId ?? -1)))
                  .not())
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
          ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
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
    final live = row.durationSeconds == null;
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
          note: r.readTable(_db.workoutExercises).note,
          noteHint: live ? await _latestNote(r.readTable(_db.exercises).id) : null,
          oneOffRest: _duration(r.readTable(_db.workoutExercises).restSeconds),
          supersetGroup: r.readTable(_db.workoutExercises).supersetGroup,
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

  Future<String?> _latestNote(int exerciseId) async {
    final row = await (_db.select(_db.workoutExercises).join(
            [innerJoin(_db.workouts, _db.workouts.id.equalsExp(_db.workoutExercises.workoutId))])
          ..where(_db.workoutExercises.exerciseId.equals(exerciseId) &
              _db.workoutExercises.note.isNotNull() &
              _db.workouts.durationSeconds.isNotNull())
          ..orderBy([OrderingTerm.desc(_db.workouts.startedAt)])
          ..limit(1))
        .getSingleOrNull();
    return row?.readTable(_db.workoutExercises).note;
  }

  /// Changes the Exercise of a logged Exercise. Without ticked Sets it changes in place. With ticked
  /// Sets, they stay under the old Exercise and the new one follows it with the other Sets.
  /// Sets that move to the new Exercise are emptied: their values were for the old one.
  Future<void> replaceExercise(int loggedExerciseId, int exerciseId) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).getSingle();
      final done = await (_db.select(_db.workoutSets)
            ..where((s) => s.workoutExerciseId.equals(loggedExerciseId) & s.done.equals(true)))
          .get();
      var target = loggedExerciseId;
      if (done.isEmpty) {
        await (_db.update(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId)))
            .write(WorkoutExercisesCompanion(
                exerciseId: Value(exerciseId), note: const Value(null), restSeconds: const Value(null)));
      } else {
        target = await _insertExercise(row.workoutId, exerciseId);
        await (_db.update(_db.workoutExercises)..where((e) => e.id.equals(target)))
            .write(WorkoutExercisesCompanion(supersetGroup: Value(row.supersetGroup)));
        await _renumber(row.workoutId,
            (ids) => ids..remove(target)..insert(ids.indexOf(loggedExerciseId) + 1, target));
      }
      await (_db.update(_db.workoutSets)
            ..where((s) => s.workoutExerciseId.equals(loggedExerciseId) & s.done.equals(false)))
          .write(WorkoutSetsCompanion(
              workoutExerciseId: Value(target),
              weightKg: const Value(null),
              reps: const Value(null),
              durationSeconds: const Value(null),
              distanceKm: const Value(null)));
    });
    _changed();
  }

  /// Sets the note of a logged Exercise. Empty removes it.
  Future<void> setNote(int loggedExerciseId, String? note) async {
    final text = note?.trim() ?? '';
    await (_db.update(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId)))
        .write(WorkoutExercisesCompanion(note: Value(text.isEmpty ? null : text)));
    _changed();
  }

  /// Sets the rest time of a logged Exercise; zero is off. With [remember] the Exercise keeps it for
  /// later Workouts, else it holds for this logged Exercise only. A running rest of it restarts.
  Future<void> setRest(int loggedExerciseId, Duration rest, {bool remember = true}) async {
    await _db.transaction(() async {
      final logged = _db.update(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId));
      await logged.write(WorkoutExercisesCompanion(restSeconds: Value(remember ? null : rest.inSeconds)));
      if (remember) {
        final row = await (_db.select(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).getSingle();
        await (_db.update(_db.exercises)..where((e) => e.id.equals(row.exerciseId)))
            .write(ExercisesCompanion(restSeconds: Value(rest.inSeconds)));
      }
    });
    if (_resting == loggedExerciseId && (_rest.remaining ?? Duration.zero) > Duration.zero) {
      await _rest.start(rest);
    }
    _changed();
  }

  /// Removes the logged Exercise and its Sets.
  Future<void> removeExercise(int loggedExerciseId) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).getSingle();
      await (_db.delete(_db.workoutSets)..where((s) => s.workoutExerciseId.equals(loggedExerciseId))).go();
      await (_db.delete(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).go();
      await _renumber(row.workoutId, (ids) => ids);
      await _dissolveLone(row.workoutId);
    });
    _changed();
  }

  /// Moves the logged Exercise to [index] (0 first) in its Workout. A Superset stays in one piece:
  /// a move out of it takes the whole Superset, and a move into one goes past it.
  Future<void> moveExercise(int loggedExerciseId, int index) async {
    await _db.transaction(() async {
      final rows = await _rows(await _workoutId(loggedExerciseId));
      final from = rows.indexWhere((r) => r.id == loggedExerciseId);
      final group = {for (final r in rows) r.id: r.supersetGroup};
      await _renumber(rows.first.workoutId, (ids) {
        final moved = [...ids]..removeAt(from);
        final to = index.clamp(0, moved.length);
        moved.insert(to, loggedExerciseId);
        final own = group[loggedExerciseId];
        final block = [
          for (final id in ids)
            if (id == loggedExerciseId || (own != null && group[id] == own)) id,
        ];
        final first = moved.indexWhere(block.contains);
        // Still in one piece: a new order inside the Superset.
        if (block.length > 1 && moved.skip(first).take(block.length).every(block.contains)) return moved;
        final rest = [...ids]..removeWhere(block.contains);
        var at = moved.take(to).where((id) => !block.contains(id)).length;
        while (at > 0 && at < rest.length && group[rest[at]] != null && group[rest[at]] == group[rest[at - 1]]) {
          at += to > from ? 1 : -1;
        }
        return rest..insertAll(at, block);
      });
    });
    _changed();
  }

  /// Puts two logged Exercises of one Workout, and the Supersets they are in, into one Superset.
  /// Its Exercises move next to each other, at the place of the first one.
  Future<void> linkSuperset(int loggedExerciseId, int otherId) async {
    await _db.transaction(() async {
      final rows = await _rows(await _workoutId(loggedExerciseId));
      final picked = rows.where((r) => r.id == loggedExerciseId || r.id == otherId).toList();
      final old = {for (final r in picked) ?r.supersetGroup};
      final group = old.firstOrNull ?? rows.fold(0, (m, r) => max(m, r.supersetGroup ?? 0)) + 1;
      final members = [
        for (final r in rows)
          if (picked.contains(r) || old.contains(r.supersetGroup)) r.id,
      ];
      await (_db.update(_db.workoutExercises)..where((e) => e.id.isIn(members)))
          .write(WorkoutExercisesCompanion(supersetGroup: Value(group)));
      await _renumber(rows.first.workoutId, (ids) {
        final at = ids.indexOf(members.first);
        return ids..removeWhere(members.contains)..insertAll(at, members);
      });
    });
    _changed();
  }

  /// Takes the logged Exercise out of its Superset. It moves below the Exercises that stay.
  Future<void> unlinkSuperset(int loggedExerciseId) async {
    await _db.transaction(() async {
      final rows = await _rows(await _workoutId(loggedExerciseId));
      final row = rows.singleWhere((r) => r.id == loggedExerciseId);
      if (row.supersetGroup == null) return;
      final members = rows.where((r) => r.supersetGroup == row.supersetGroup);
      final last = members.last.id;
      // A pair ends here, so there is nothing to move below.
      if (members.length > 2 && last != row.id) {
        await _renumber(row.workoutId, (ids) => ids..remove(row.id)..insert(ids.indexOf(last) + 1, row.id));
      }
      await (_db.update(_db.workoutExercises)..where((e) => e.id.equals(row.id)))
          .write(const WorkoutExercisesCompanion(supersetGroup: Value(null)));
      await _dissolveLone(row.workoutId);
    });
    _changed();
  }

  /// A Superset needs two Exercises: clears the group of one that is alone.
  Future<void> _dissolveLone(int workoutId) async {
    final rows = await _rows(workoutId);
    final lone = [
      for (final r in rows)
        if (r.supersetGroup != null && rows.where((o) => o.supersetGroup == r.supersetGroup).length == 1) r.id,
    ];
    await (_db.update(_db.workoutExercises)..where((e) => e.id.isIn(lone)))
        .write(const WorkoutExercisesCompanion(supersetGroup: Value(null)));
  }

  Future<int> _workoutId(int loggedExerciseId) async =>
      (await (_db.select(_db.workoutExercises)..where((e) => e.id.equals(loggedExerciseId))).getSingle()).workoutId;

  /// The logged Exercises of a Workout, in order.
  Future<List<WorkoutExerciseRow>> _rows(int workoutId) => (_db.select(_db.workoutExercises)
        ..where((e) => e.workoutId.equals(workoutId))
        ..orderBy([(e) => OrderingTerm(expression: e.position)]))
      .get();

  /// Writes positions 0, 1, 2... in the order [reorder] returns.
  Future<void> _renumber(int workoutId, List<int> Function(List<int> ids) reorder) async {
    final ids = reorder([for (final r in await _rows(workoutId)) r.id]);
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
      {required SetType type,
      double? weightKg,
      int? reps,
      int? targetMinReps,
      int? targetMaxReps,
      int? durationSeconds,
      double? distanceKm}) {
    return _db.into(_db.workoutSets).insert(WorkoutSetsCompanion.insert(
          workoutExerciseId: loggedExerciseId,
          type: type,
          weightKg: Value(weightKg),
          reps: Value(reps),
          targetMinReps: Value(targetMinReps),
          targetMaxReps: Value(targetMaxReps),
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

  /// Replaces the stored duration of a finished Workout.
  Future<void> setDuration(int id, Duration duration) async {
    await (_db.update(_db.workouts)..where((w) => w.id.equals(id)))
        .write(WorkoutsCompanion(durationSeconds: Value(duration.inSeconds)));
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
    if (done) {
      final row = await (_db.select(_db.workoutSets).join([
        innerJoin(_db.workoutExercises, _db.workoutExercises.id.equalsExp(_db.workoutSets.workoutExerciseId)),
        innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.workoutExercises.exerciseId)),
      ])
            ..where(_db.workoutSets.id.equals(setId)))
          .getSingle();
      final logged = row.readTable(_db.workoutExercises);
      // In a Superset, the next Exercise follows at once: only the last one starts a rest.
      final group = logged.supersetGroup;
      if (group == null || (await _rows(logged.workoutId)).lastWhere((r) => r.supersetGroup == group).id == logged.id) {
        _resting = logged.id;
        await _rest.start(_duration(logged.restSeconds ?? row.readTable(_db.exercises).restSeconds));
      }
    }
    _changed();
  }
}
