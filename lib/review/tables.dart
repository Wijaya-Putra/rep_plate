import 'package:drift/drift.dart';

/// One body-weight measurement on a date. [date] is local midnight.
@DataClassName('WeightEntry')
class WeightEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  RealColumn get kg => real()();
}
