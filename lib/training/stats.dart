import 'dart:math';

import '../database.dart';
import '../dates.dart';
import '../settings.dart';
import 'met.dart';
import 'tables.dart';
import 'workout_log.dart';

export 'met.dart' show Effort, weightTrainingMet;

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
    this.bestSet,
  );

  /// Heaviest weight, or the lowest assistance for Assisted Bodyweight.
  final double? bestWeightKg;
  final double? bestOneRepMaxKg;

  /// Most reps for each weight.
  final Map<double, int> mostRepsAtWeight;
  final double? bestSetVolumeKg;

  /// The Set with the best weight, then the most reps. Without a weight: the most reps, distance or time.
  final WorkoutSet? bestSet;
}

/// One Workout's Sets of an Exercise.
class ExerciseSession {
  const ExerciseSession(this.workoutId, this.name, this.startedAt, this.sets, this.topWeightKg);
  final int workoutId;

  /// The name of the Workout.
  final String name;
  final DateTime startedAt;
  final List<WorkoutSet> sets;

  /// Heaviest weight, or the lowest assistance for Assisted Bodyweight. Warm-up Sets are left out.
  final double? topWeightKg;
}

enum WeekMeasure { duration, volume, reps }

/// A finished Workout with its totals. [records] has, by Exercise id, the best Set of each Exercise
/// where this Workout lifted more than every earlier Workout did.
class RecentWorkout {
  const RecentWorkout(this.workout, this.summary, this.records);
  final Workout workout;
  final WorkoutSummary summary;
  final Map<int, WorkoutSet> records;
  int get personalRecords => records.length;
}

/// A ticked Set that beat [beatKg], the heaviest weight of its Exercise until then.
class NewRecord {
  const NewRecord(this.exercise, this.set, this.beatKg);
  final Exercise exercise;
  final WorkoutSet set;
  final double beatKg;
}

/// The Volume of one Set in kg, planned or done: the one rule for every total. A warm-up Set and an
/// Exercise Type without an external weight add 0.
double setVolumeKg(ExerciseType exercise, SetType type, {required double? weightKg, required int? reps}) =>
    type == SetType.warmUp || !TrainingStats._external(exercise) ? 0 : (weightKg ?? 0) * (reps ?? 0);

/// Volume, calories burned, Personal Records and Exercise history.
class TrainingStats {
  TrainingStats(this._workoutLog, this._weightKg, this._settings, this._fillMets);

  final WorkoutLog _workoutLog;
  final Future<double?> Function() _weightKg;
  final Settings _settings;

  /// Makes sure that every built-in Exercise has its MET. Await it before a read of Workouts for an estimate.
  final Future<void> Function() _fillMets;

  /// Volume counts only Exercise Types with an external weight and reps.
  static bool _external(ExerciseType t) =>
      t == ExerciseType.weightReps || t == ExerciseType.weightedBodyweight;

  Iterable<WorkoutSet> _working(LoggedExercise e) =>
      e.sets.where((s) => s.type != SetType.warmUp);

  Future<WorkoutSummary> summary(int workoutId) async {
    await _fillMets();
    return _summarize(await _workoutLog.workout(workoutId), await _weightKg());
  }

  /// The estimate in kcal if the Workout had lasted [duration], or null without a body weight.
  Future<int?> estimateFor(int workoutId, Duration duration) async {
    await _fillMets();
    final kg = await _weightKg();
    return kg == null ? null : _estimate(await _workoutLog.workout(workoutId), kg, duration).round();
  }

  WorkoutSummary _summarize(Workout w, double? kg) {
    var volume = 0.0;
    var reps = 0;
    for (final e in w.exercises) {
      for (final s in _working(e)) {
        reps += s.reps ?? 0;
        volume += setVolumeKg(e.exercise.type, s.type, weightKg: s.weightKg, reps: s.reps);
      }
    }
    return WorkoutSummary(
      volume,
      reps,
      w.caloriesBurntOverride ?? (kg == null || w.duration == null ? null : _estimate(w, kg)),
      w.caloriesBurntOverride == null,
    );
  }

  /// MET x hours x kg: each Set with its own time at the MET of its Exercise, the rest of the
  /// Workout clock (never below zero) at the strength MET.
  double _estimate(Workout w, double kg, [Duration? duration]) {
    var metSeconds = 0.0;
    var setSeconds = 0;
    for (final e in w.exercises) {
      final seconds = e.sets.fold(0, (sum, s) => sum + (s.durationSeconds ?? 0));
      setSeconds += seconds;
      metSeconds += (e.exercise.met ?? weightTrainingMet) * seconds;
    }
    final leftover = max(0, (duration ?? w.duration!).inSeconds - setSeconds);
    return (metSeconds + weightTrainingMet * leftover) * kg / 3600;
  }

  /// Per-week totals of finished Workouts, oldest first, ending with the week of [now].
  /// Duration is in minutes, Volume in kg.
  Future<List<double>> weeklySeries(WeekMeasure m, {required DateTime now, int weeks = 8}) async {
    final thisWeek = startOfWeek(now, (await _settings.read()).weekStartDay);
    final series = List.filled(weeks, 0.0);
    for (final w in await _workoutLog.pastWorkouts()) {
      final day = dateOnly(w.startedAt);
      // Whole days, rounded: a DST shift makes a day 23 or 25 hours.
      final i = weeks - 1 - ((thisWeek.difference(day).inHours / 24).round() + 6) ~/ 7;
      if (i < 0 || i >= weeks) continue;
      series[i] += switch (m) {
        WeekMeasure.duration => w.duration!.inSeconds / 60,
        WeekMeasure.volume => (await summary(w.id)).volumeKg,
        WeekMeasure.reps => (await summary(w.id)).totalReps,
      };
    }
    return series;
  }

  /// Calories Burnt over the Workouts that started on [day]. Workouts without a value add 0.
  Future<double> caloriesBurntOn(DateTime day) async {
    final d = dateOnly(day);
    return (await caloriesBurntByDay(d, DateTime(d.year, d.month, d.day + 1)))[d] ?? 0;
  }

  /// [caloriesBurntOn] for each day from [from] up to, not including, [to] that has a Workout.
  Future<Map<DateTime, double>> caloriesBurntByDay(DateTime from, DateTime to) async {
    final days = <DateTime, double>{};
    for (final w in await _workoutLog.pastWorkouts()) {
      if (w.startedAt.isBefore(from) || !w.startedAt.isBefore(to)) continue;
      final kcal = (await summary(w.id)).caloriesBurnt ?? 0;
      days.update(dateOnly(w.startedAt), (sum) => sum + kcal, ifAbsent: () => kcal);
    }
    return days;
  }

  /// The newest finished Workouts with their totals and Personal Records; all of them when [limit] is null.
  Future<List<RecentWorkout>> recent({int? limit = 5}) async {
    await _fillMets();
    final all = await _workoutLog.pastWorkouts(); // newest first
    final kg = await _weightKg();
    final best = <int, double>{}; // heaviest weight of each Exercise so far
    final result = <RecentWorkout>[];
    for (final w in all.reversed) {
      final tops = <int, WorkoutSet>{};
      for (final e in w.exercises.where((e) => _external(e.exercise.type))) {
        for (final s in _working(e)) {
          final top = tops[e.exercise.id];
          final (weight, reps) = (s.weightKg ?? 0, s.reps ?? 0);
          if (top == null || weight > top.weightKg! || (weight == top.weightKg && reps > (top.reps ?? 0))) {
            if (weight > 0) tops[e.exercise.id] = s;
          }
        }
      }
      final records = <int, WorkoutSet>{};
      for (final MapEntry(key: exercise, value: set) in tops.entries) {
        final earlier = best[exercise];
        if (_isRecord(set.weightKg!, earlier)) records[exercise] = set;
        best[exercise] = max(earlier ?? 0, set.weightKg!);
      }
      result.add(RecentWorkout(w, _summarize(w, kg), records));
    }
    final newest = result.reversed;
    return (limit == null ? newest : newest.take(limit)).toList();
  }

  /// A weight is a Personal Record when it beats an earlier one: the first result of an Exercise beats nothing.
  static bool _isRecord(double kg, double? earlierKg) => earlierKg != null && earlierKg > 0 && kg > earlierKg;

  /// The Personal Record that the ticked Set [setId] of a Workout in progress made, or null.
  /// Same rule as [RecentWorkout.personalRecords]: the first result of an Exercise beats nothing.
  Future<NewRecord?> newRecord(int workoutId, int setId) async {
    final w = await _workoutLog.workout(workoutId);
    final e = w.exercises.where((e) => e.sets.any((s) => s.id == setId)).firstOrNull;
    if (e == null || !_external(e.exercise.type)) return null;
    final set = _working(e).where((s) => s.id == setId && s.done).firstOrNull;
    if (set == null) return null;
    final earlier = (await records(e.exercise.id)).bestWeightKg;
    final beat = [
      for (final x in w.exercises.where((x) => x.exercise.id == e.exercise.id))
        for (final s in _working(x))
          if (s.done && s.id != setId) s.weightKg ?? 0.0,
    ].fold(earlier ?? 0, max);
    return _isRecord(set.weightKg ?? 0, beat) ? NewRecord(e.exercise, set, beat) : null;
  }

  static double? _best(Iterable<double> xs, double Function(double, double) pick) =>
      xs.isEmpty ? null : xs.reduce(pick);

  static double? _topWeight(ExerciseType t, Iterable<WorkoutSet> sets) =>
      _best(sets.map((s) => s.weightKg).nonNulls, t == ExerciseType.assistedBodyweight ? min : max);

  /// Above 0 when [a] is a better Set than [b].
  static int _compare(ExerciseType t, WorkoutSet a, WorkoutSet b) {
    List<double> score(WorkoutSet s) => [
      t == ExerciseType.assistedBodyweight ? -(s.weightKg ?? double.infinity) : s.weightKg ?? 0,
      (s.reps ?? 0).toDouble(),
      s.distanceKm ?? 0,
      // Over the same distance, less time is better.
      (s.durationSeconds ?? 0) * (t == ExerciseType.distanceDuration ? -1.0 : 1.0),
    ];
    final (x, y) = (score(a), score(b));
    for (var i = 0; i < x.length; i++) {
      if (x[i] != y[i]) return x[i].compareTo(y[i]);
    }
    return 0;
  }

  /// Finished Workouts with Sets of the Exercise, newest first.
  Future<List<ExerciseSession>> history(int exerciseId) async {
    final sessions = <ExerciseSession>[];
    for (final w in await _workoutLog.pastWorkouts()) {
      final logged = w.exercises.where((e) => e.exercise.id == exerciseId && e.sets.isNotEmpty).toList();
      if (logged.isEmpty) continue;
      sessions.add(ExerciseSession(w.id, w.name, w.startedAt, [for (final e in logged) ...e.sets],
          _topWeight(logged.first.exercise.type, logged.expand(_working))));
    }
    return sessions;
  }

  Future<PersonalRecords> records(int exerciseId) async {
    ExerciseType? type;
    final sets = <WorkoutSet>[];
    for (final w in await _workoutLog.pastWorkouts()) {
      for (final e in w.exercises.where((e) => e.exercise.id == exerciseId)) {
        type = e.exercise.type;
        sets.addAll(_working(e));
      }
    }
    final weighted = sets.where((s) => s.weightKg != null).toList();
    final isAssisted = type == ExerciseType.assistedBodyweight;
    final withReps = weighted.where((s) => (s.reps ?? 0) > 0);
    final repsAt = <double, int>{};
    for (final s in sets.where((s) => (s.reps ?? 0) > 0)) {
      repsAt[s.weightKg ?? 0] = max(repsAt[s.weightKg ?? 0] ?? 0, s.reps!);
    }
    final filled = sets.where((s) => type!.hasReps
        ? (s.reps ?? 0) > 0
        : (s.durationSeconds ?? 0) > 0 || (s.distanceKm ?? 0) > 0);
    return PersonalRecords(
      type == null ? null : _topWeight(type, sets),
      isAssisted
          ? null
          : _best([
              for (final s in withReps) s.weightKg! * (1 + s.reps! / 30),
            ], max),
      repsAt,
      isAssisted
          ? null
          : _best([for (final s in withReps) s.weightKg! * s.reps!], max),
      filled.isEmpty ? null : filled.reduce((a, b) => _compare(type!, b, a) > 0 ? b : a),
    );
  }
}
