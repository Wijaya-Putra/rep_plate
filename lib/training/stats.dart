import 'dart:math';

import '../targets.dart';
import 'tables.dart';
import 'workout_log.dart';

/// MET of general weight training (Compendium of Physical Activities, "resistance training, general").
const weightTrainingMet = 5.0;

/// Totals of one Workout. Warm-up Sets are left out.
class WorkoutSummary {
  const WorkoutSummary(this.volumeKg, this.totalReps, this.caloriesBurnt, this.caloriesBurntIsEstimate);

  /// Sum of external kg x reps. Bodyweight and Assisted Sets add 0.
  final double volumeKg;
  final int totalReps;

  /// Information only: it never changes the Calorie Target. Null without a duration or a profile.
  final double? caloriesBurnt;

  /// False when [caloriesBurnt] was typed by the user.
  final bool caloriesBurntIsEstimate;
}

/// The Personal Records of one Exercise. Warm-up Sets are left out.
class PersonalRecords {
  const PersonalRecords(
    this.bestWeightKg,
    this.bestOneRepMaxKg,
    this.mostRepsAtWeight,
    this.bestSetVolumeKg,
  );

  /// Heaviest weight, or the lowest assistance for Assisted Bodyweight.
  final double? bestWeightKg;
  final double? bestOneRepMaxKg;

  /// Most reps for each weight.
  final Map<double, int> mostRepsAtWeight;
  final double? bestSetVolumeKg;
}

/// One Workout's Sets of an Exercise.
class ExerciseSession {
  const ExerciseSession(this.workoutId, this.startedAt, this.sets);
  final int workoutId;
  final DateTime startedAt;
  final List<WorkoutSet> sets;
}

/// Volume, calories burned, Personal Records and Exercise history.
class TrainingStats {
  TrainingStats(this._workoutLog, this._profile);

  final WorkoutLog _workoutLog;
  final Future<Profile?> Function() _profile;

  /// Volume counts only Exercise Types with an external weight and reps.
  static bool _external(ExerciseType t) =>
      t == ExerciseType.weightReps || t == ExerciseType.weightedBodyweight;

  Iterable<WorkoutSet> _working(LoggedExercise e) =>
      e.sets.where((s) => s.type != SetType.warmUp);

  Future<WorkoutSummary> summary(int workoutId) async {
    final w = await _workoutLog.workout(workoutId);
    var volume = 0.0;
    var reps = 0;
    for (final e in w.exercises) {
      for (final s in _working(e)) {
        reps += s.reps ?? 0;
        if (_external(e.exercise.type)) {
          volume += (s.weightKg ?? 0) * (s.reps ?? 0);
        }
      }
    }
    final kg = (await _profile())?.weightKg;
    final hours = w.duration == null ? null : w.duration!.inSeconds / 3600;
    return WorkoutSummary(
      volume,
      reps,
      w.caloriesBurntOverride ??
          (kg == null || hours == null ? null : weightTrainingMet * kg * hours),
      w.caloriesBurntOverride == null,
    );
  }

  /// Finished Workouts with Sets of the Exercise, newest first.
  Future<List<ExerciseSession>> history(int exerciseId) async => [
    for (final w in await _workoutLog.pastWorkouts())
      if (w.exercises.any((e) => e.exercise.id == exerciseId))
        ExerciseSession(w.id, w.startedAt, [
          for (final e in w.exercises.where((e) => e.exercise.id == exerciseId))
            ...e.sets,
        ]),
  ];

  Future<PersonalRecords> records(int exerciseId) async {
    final assisted = <bool>{};
    final sets = <WorkoutSet>[];
    for (final w in await _workoutLog.pastWorkouts()) {
      for (final e in w.exercises.where((e) => e.exercise.id == exerciseId)) {
        assisted.add(e.exercise.type == ExerciseType.assistedBodyweight);
        sets.addAll(_working(e));
      }
    }
    final weighted = sets.where((s) => s.weightKg != null).toList();
    final isAssisted = assisted.contains(true);
    double? best(Iterable<double> xs, double Function(double, double) pick) =>
        xs.isEmpty ? null : xs.reduce(pick);
    final withReps = weighted.where((s) => (s.reps ?? 0) > 0);
    final repsAt = <double, int>{};
    for (final s in sets.where((s) => (s.reps ?? 0) > 0)) {
      repsAt[s.weightKg ?? 0] = max(repsAt[s.weightKg ?? 0] ?? 0, s.reps!);
    }
    return PersonalRecords(
      best([for (final s in weighted) s.weightKg!], isAssisted ? min : max),
      isAssisted
          ? null
          : best([
              for (final s in withReps) s.weightKg! * (1 + s.reps! / 30),
            ], max),
      repsAt,
      isAssisted
          ? null
          : best([for (final s in withReps) s.weightKg! * s.reps!], max),
    );
  }
}
