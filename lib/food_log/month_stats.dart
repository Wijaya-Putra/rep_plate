import '../dates.dart';
import '../settings.dart';

/// Food stats of one calendar month.
class FoodMonth {
  const FoodMonth(
      {required this.dailyAverage,
      required this.daysLogged,
      required this.days,
      required this.weeks,
      required this.underTarget,
      required this.over,
      required this.bestStreak});

  /// kcal per logged day; null when no day has calories.
  final double? dailyAverage;
  final int daysLogged;

  /// Days of the month up to today.
  final int days;

  /// First day and kcal per logged day of each week, clipped to the month.
  final List<(DateTime, double?)> weeks;

  /// Logged days by 'kcal left'; null when there is no Calorie Target.
  final int? underTarget, over;

  /// The longest run of consecutive days with an entry that are not over.
  final int bestStreak;
}

/// [eaten] has one key for each day with an entry; its value is null when no entry of the day has calories.
/// [burnt] is the Calories Burnt of each day with a Workout.
/// A day is over when its 'AppSettings.caloriesLeft' are below zero.
FoodMonth foodMonthOf(DateTime month, Map<DateTime, double?> eaten,
    {required Map<DateTime, double> burnt, required int? target, required AppSettings settings, required DateTime today}) {
  final end = DateTime(month.year, month.month + 1);
  double? average(Iterable<double> kcal) => kcal.isEmpty ? null : kcal.reduce((a, b) => a + b) / kcal.length;

  final weeks = <(DateTime, double?)>[];
  for (var from = DateTime(month.year, month.month); from.isBefore(end);) {
    final week = startOfWeek(from, settings.weekStartDay);
    final next = DateTime(week.year, week.month, week.day + 7);
    weeks.add((
      from,
      average([
        for (final e in eaten.entries)
          if (!e.key.isBefore(from) && e.key.isBefore(next)) ?e.value,
      ])
    ));
    from = next;
  }

  var under = 0, over = 0, streak = 0, best = 0;
  for (var d = DateTime(month.year, month.month); d.isBefore(end); d = DateTime(d.year, d.month, d.day + 1)) {
    final isOver = target != null && settings.caloriesLeft(target, burnt: burnt[d] ?? 0, eaten: eaten[d] ?? 0) < 0;
    if (!eaten.containsKey(d)) {
      streak = 0;
    } else if (isOver) {
      over++;
      streak = 0;
    } else {
      under++;
      if (++streak > best) best = streak;
    }
  }

  final current = today.year == month.year && today.month == month.month;
  return FoodMonth(
      dailyAverage: average(eaten.values.nonNulls),
      daysLogged: eaten.length,
      days: current ? today.day : DateTime(end.year, end.month, 0).day,
      weeks: weeks,
      underTarget: target == null ? null : under,
      over: target == null ? null : over,
      bestStreak: best);
}
