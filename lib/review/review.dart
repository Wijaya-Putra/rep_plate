import 'package:drift/drift.dart';

import '../database.dart';
import 'clock.dart';

export 'clock.dart';

/// Weight Entries and the 7-day trend.
class Review {
  Review(this._db, this._changed, this._clock);

  final AppDatabase _db;
  final void Function() _changed;
  final Clock _clock;

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Logs a Weight Entry on [date] (default: today). Returns its id.
  Future<int> logWeight(double kg, {DateTime? date}) async {
    final id = await _db.into(_db.weightEntries).insert(
        WeightEntriesCompanion.insert(date: _day(date ?? _clock.now()), kg: kg));
    _changed();
    return id;
  }

  Future<void> editWeight(int id, {required double kg, required DateTime date}) async {
    await (_db.update(_db.weightEntries)..where((t) => t.id.equals(id)))
        .write(WeightEntriesCompanion(kg: Value(kg), date: Value(_day(date))));
    _changed();
  }

  Future<void> deleteWeight(int id) async {
    await (_db.delete(_db.weightEntries)..where((t) => t.id.equals(id))).go();
    _changed();
  }

  /// Oldest first.
  Future<List<WeightEntry>> weightEntries() => (_db.select(_db.weightEntries)
        ..orderBy([(t) => OrderingTerm(expression: t.date), (t) => OrderingTerm(expression: t.id)]))
      .get();

  /// One point per date with an entry: the average of all entries in the 7 days ending that date.
  Future<List<TrendPoint>> weightTrend() async {
    final entries = await weightEntries();
    return [
      for (final date in {for (final e in entries) e.date})
        TrendPoint(date, _average([
          for (final e in entries)
            if (!e.date.isAfter(date) && !e.date.isBefore(DateTime(date.year, date.month, date.day - 6))) e.kg
        ])),
    ];
  }

  static double _average(List<double> xs) => xs.reduce((a, b) => a + b) / xs.length;
}

class TrendPoint {
  const TrendPoint(this.date, this.kg);
  final DateTime date;
  final double kg;
}
