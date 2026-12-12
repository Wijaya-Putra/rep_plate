import 'package:drift/drift.dart';

/// One body-weight measurement on a date. [date] is local midnight.
@DataClassName('WeightEntry')
class WeightEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  RealColumn get kg => real()();
}

/// One row only (id 1): Weekly Review settings. [weekStartDay] is the first day of the week of the whole app. Days are DateTime.monday..sunday (1..7).
@DataClassName('ReviewSettingsRow')
class ReviewSettingsRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get weekStartDay => integer().withDefault(const Constant(DateTime.monday))();
  IntColumn get reviewDay => integer().withDefault(const Constant(DateTime.sunday))();
  IntColumn get hour => integer().withDefault(const Constant(19))();
  IntColumn get minute => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One row only (id 1): the automatic backup folder and the review moment of the last backup.
@DataClassName('AutoBackupRow')
class AutoBackupRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get folder => text().nullable()();
  DateTimeColumn get lastReview => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
