import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../database.dart';
import 'met.dart';
import 'tables.dart';

export '../database.dart' show Exercise;
export 'tables.dart' show ExerciseType;

/// Exercise library: the bundled free-exercise-db plus the user's custom Exercises.
class Training {
  Training(this._db, this._notify);

  final AppDatabase _db;
  final void Function() _notify;

  static const _library = 'assets/exercises/exercises.json';

  late final Future<void> _loaded = _loadLibrary();

  /// Copies the bundled library into the database once. No network.
  /// shortcut: a newer free-exercise-db in a later app version is not merged in; add a version check then.
  Future<void> _loadLibrary() async {
    final existing = await (_db.select(_db.exercises)..where((e) => e.sourceId.isNotNull())
          ..limit(1))
        .get();
    final raw = jsonDecode(await rootBundle.loadString(_library)) as List;
    if (existing.isNotEmpty) {
      // A library copied before MET existed: fill in the MET once.
      final missing = await (_db.select(_db.exercises)..where((e) => e.sourceId.isNotNull() & e.met.isNull())).get();
      if (missing.isEmpty) return;
      final byId = {for (final e in raw.cast<Map<String, dynamic>>()) e['id'] as String: e};
      await _db.batch((b) {
        for (final m in missing) {
          final e = byId[m.sourceId];
          if (e == null) continue;
          b.update(_db.exercises, ExercisesCompanion(met: Value(builtInMet(m.name, e['category'] as String?))),
              where: (t) => t.id.equals(m.id));
        }
      });
      return;
    }
    await _db.batch((b) => b.insertAll(_db.exercises, [
          for (final e in raw.cast<Map<String, dynamic>>())
            ExercisesCompanion.insert(
              sourceId: Value(e['id'] as String),
              name: e['name'] as String,
              met: Value(builtInMet(e['name'] as String, e['category'] as String?)),
              type: _typeOf(e),
              equipment: Value(e['equipment'] as String?),
              primaryMuscles: (e['primaryMuscles'] as List).cast<String>(),
              secondaryMuscles: (e['secondaryMuscles'] as List).cast<String>(),
              instructions: (e['instructions'] as List).cast<String>(),
              // Images are flattened into one asset folder: "Id/0.jpg" -> "Id_0.jpg".
              images: [
                for (final i in (e['images'] as List).cast<String>())
                  'assets/exercises/${i.replaceAll('/', '_')}'
              ],
            ),
        ]));
  }

  /// Exercises in name order. [query] matches part of the name; [muscle] matches a primary muscle.
  Future<List<Exercise>> exercises({String query = '', String? muscle, String? equipment}) async {
    await _loaded;
    final s = _db.select(_db.exercises)
      ..where((e) => e.name.like('%${query.trim()}%'))
      ..orderBy([(e) => OrderingTerm(expression: e.name.lower())]);
    if (equipment != null) s.where((e) => e.equipment.equals(equipment));
    if (muscle != null) s.where((e) => e.primaryMuscles.like('%${jsonEncode(muscle)}%'));
    return s.get();
  }

  /// Primary muscles that occur in the library, sorted, for filters.
  Future<List<String>> muscles() async =>
      ((await exercises()).expand((e) => e.primaryMuscles).toSet().toList())..sort();

  /// Equipment values that occur in the library, sorted, for filters.
  Future<List<String>> equipment() async =>
      ((await exercises()).map((e) => e.equipment).nonNulls.toSet().toList())..sort();

  /// Remembers the rest time of an Exercise; zero is off.
  Future<void> setRest(int exerciseId, Duration rest) async {
    await (_db.update(_db.exercises)..where((e) => e.id.equals(exerciseId)))
        .write(ExercisesCompanion(restSeconds: Value(rest.inSeconds)));
    _notify();
  }

  Future<Exercise> createExercise({
    required String name,
    required ExerciseType type,
    String? equipment,
    String? muscle,
    List<String> otherMuscles = const [],
    Effort effort = Effort.moderate,
  }) async {
    await _loaded;
    final e = await _db.into(_db.exercises).insertReturning(ExercisesCompanion.insert(
          name: name.trim(),
          type: type,
          equipment: Value(equipment),
          primaryMuscles: [?muscle],
          secondaryMuscles: otherMuscles,
          instructions: const [],
          images: const [],
          met: Value(effort.met),
        ));
    _notify();
    return e;
  }

  /// True when a Workout or a Routine has the Exercise.
  Future<bool> isUsed(int exerciseId) async {
    final inWorkout = await (_db.select(_db.workoutExercises)
          ..where((e) => e.exerciseId.equals(exerciseId))
          ..limit(1))
        .get();
    if (inWorkout.isNotEmpty) return true;
    final inRoutine = await (_db.select(_db.routineExercises)
          ..where((e) => e.exerciseId.equals(exerciseId))
          ..limit(1))
        .get();
    return inRoutine.isNotEmpty;
  }

  /// Changes a custom Exercise; a built-in one stays as it is. A used Exercise keeps its type,
  /// because its Sets have the fields of that type. Without an [effort] the MET stays.
  Future<Exercise> updateExercise(
    int id, {
    required String name,
    required ExerciseType type,
    String? equipment,
    String? muscle,
    List<String> otherMuscles = const [],
    Effort? effort,
  }) async {
    final e = await _db.transaction(() async {
      final used = await isUsed(id);
      await (_db.update(_db.exercises)..where((e) => e.id.equals(id) & e.sourceId.isNull())).write(ExercisesCompanion(
        name: Value(name.trim()),
        type: used ? const Value.absent() : Value(type),
        equipment: Value(equipment),
        primaryMuscles: Value([?muscle]),
        secondaryMuscles: Value(otherMuscles),
        met: effort == null ? const Value.absent() : Value(effort.met),
      ));
      return (_db.select(_db.exercises)..where((e) => e.id.equals(id))).getSingle();
    });
    _notify();
    return e;
  }

  /// Deletes a custom Exercise that no Workout or Routine has. False when it stays.
  Future<bool> deleteExercise(int id) async {
    final deleted = await _db.transaction(() async {
      if (await isUsed(id)) return 0;
      return (_db.delete(_db.exercises)..where((e) => e.id.equals(id) & e.sourceId.isNull())).go();
    });
    _notify();
    return deleted > 0;
  }
}

/// Maps a free-exercise-db entry to an Exercise Type from its category, equipment and name.
ExerciseType _typeOf(Map<String, dynamic> e) {
  final String name = e['name'];
  final String category = e['category'];
  final String? equipment = e['equipment'];
  bool has(String pattern) => RegExp(pattern).hasMatch(name);
  if (category == 'stretching') return ExerciseType.duration;
  if (category == 'cardio') {
    return has('Bicycl|Bike|Running|Jogging|Walking|Rowing|Skating|Elliptical|Sprint')
        ? ExerciseType.distanceDuration
        : ExerciseType.duration;
  }
  if (has(r'Isometric|^Plank$|^Side Bridge$|One Handed Hang')) return ExerciseType.duration;
  if (has('Assisted')) return ExerciseType.assistedBodyweight;
  if (has('^Weighted')) return ExerciseType.weightedBodyweight;
  if (category == 'strongman' && has('Walk|Carry|Drag|Sled Push')) return ExerciseType.weightDistance;
  if (equipment == null || equipment == 'body only') return ExerciseType.bodyweightReps;
  return ExerciseType.weightReps;
}
