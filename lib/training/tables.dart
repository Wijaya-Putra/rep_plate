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
}

class StringList extends TypeConverter<List<String>, String> {
  const StringList();

  @override
  List<String> fromSql(String fromDb) => (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
