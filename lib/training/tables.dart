import 'dart:convert';

import 'package:drift/drift.dart';

/// The kind of measurement an Exercise uses. Stored as the index: append only.
enum ExerciseType {
  weightReps('Weight & Reps'),
  bodyweightReps('Bodyweight Reps'),
  weightedBodyweight('Weighted Bodyweight'),
  assistedBodyweight('Assisted Bodyweight'),
  duration('Duration'),
  weightDuration('Weight & Duration'),
  distanceDuration('Distance & Duration'),
  weightDistance('Weight & Distance');

  const ExerciseType(this.label);
  final String label;

  /// The Set fields of this type. For Assisted Bodyweight the weight is the assistance.
  bool get hasWeight => const {weightReps, weightedBodyweight, assistedBodyweight, weightDuration, weightDistance}
      .contains(this);
  bool get hasReps => const {weightReps, bodyweightReps, weightedBodyweight, assistedBodyweight}.contains(this);
  bool get hasDuration => const {duration, weightDuration, distanceDuration}.contains(this);
  bool get hasDistance => const {distanceDuration, weightDistance}.contains(this);
}

/// Stored as the index: append only.
enum SetType {
  warmUp('Warm-up', 'W'),
  normal('Normal', null),
  dropSet('Drop set', 'D'),
  failure('Failure', 'F');

  const SetType(this.label, this.mark);
  final String label;

  /// Shown instead of the Set number; null for a normal Set.
  final String? mark;
}

/// [durationSeconds] is null while the Workout is in progress.
@DataClassName('WorkoutRow')
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get durationSeconds => integer().nullable()();

  /// Typed Calories Burnt (kcal). Null means the app estimates it.
  RealColumn get caloriesBurntOverride => real().nullable()();

  /// Null (old Workouts) shows as "Workout".
  TextColumn get name => text().nullable()();
}

/// One Exercise in a Workout, at [position] (0 first).
@DataClassName('WorkoutExerciseRow')
class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId => integer().references(Workouts, #id)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get position => integer()();

  /// Exercises of one Workout with the same number are one Superset. Null: not in a Superset.
  IntColumn get supersetGroup => integer().nullable()();
  TextColumn get note => text().nullable()();

  /// Rest time for this Workout only; 0 is off; null uses the rest time of the Exercise.
  IntColumn get restSeconds => integer().nullable()();
}

/// A Set, in id order within its Exercise. Only the fields of the Exercise Type are filled.
@DataClassName('WorkoutSet')
class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutExerciseId => integer().references(WorkoutExercises, #id)();
  IntColumn get type => intEnum<SetType>()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  RealColumn get distanceKm => real().nullable()();
  /// The Rep Range of the Routine, shown as a hint while [reps] is empty. Null for a fixed number.
  IntColumn get targetMinReps => integer().nullable()();
  IntColumn get targetMaxReps => integer().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
}

/// A saved plan of Exercises with target Sets.
@DataClassName('RoutineRow')
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  /// The name of a [RoutineIcon]. Routines from before icons have the default.
  TextColumn get icon => text().withDefault(const Constant('dumbbell'))();
}

/// One Exercise in a Routine, at [position] (0 first).
@DataClassName('RoutineExerciseRow')
class RoutineExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get position => integer()();
}

/// A target Set, in id order within its Exercise. Same fields as [WorkoutSets], never done.
@DataClassName('RoutineSet')
class RoutineSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineExerciseId => integer().references(RoutineExercises, #id)();
  IntColumn get type => intEnum<SetType>()();
  RealColumn get weightKg => real().nullable()();
  /// Min reps.
  IntColumn get reps => integer().nullable()();
  /// Max reps of a Rep Range. Null means [reps] is a fixed number.
  IntColumn get maxReps => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  RealColumn get distanceKm => real().nullable()();
}

/// Built-in (from free-exercise-db, [sourceId] set) and custom ([sourceId] null) Exercises.
@DataClassName('Exercise')
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceId => text().nullable().unique()();
  TextColumn get name => text()();
  IntColumn get type => intEnum<ExerciseType>()();
  TextColumn get equipment => text().nullable()();
  TextColumn get primaryMuscles => text().map(const StringList())();
  TextColumn get secondaryMuscles => text().map(const StringList())();
  TextColumn get instructions => text().map(const StringList())();

  /// Asset paths, in order.
  TextColumn get images => text().map(const StringList())();

  /// Remembered rest time. 0 is off; null uses the default rest time.
  IntColumn get restSeconds => integer().nullable()();

  /// MET for the Calories Burnt estimate. Null uses the strength MET.
  RealColumn get met => real().nullable()();
}

class StringList extends TypeConverter<List<String>, String> {
  const StringList();

  @override
  List<String> fromSql(String fromDb) => (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
