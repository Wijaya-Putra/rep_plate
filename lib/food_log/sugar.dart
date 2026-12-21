import '../nutrition/nutrition.dart';
import 'food_log.dart';

/// The sugar of a group of Food Log Entries, such as one day. An entry with no sugar value counts as 0 g.
class SugarTotal {
  const SugarTotal(this.grams, this.foods, this.quickAddEntries);
  final double grams;

  /// The Foods with no sugar value: the first entry of each, in time order.
  final List<FoodLogEntry> foods;

  /// Quick Adds with no sugar value, in time order. They have no Food, so they are not in [foods].
  final List<FoodLogEntry> quickAddEntries;

  int get quickAdds => quickAddEntries.length;

  /// True when an entry has no sugar value, so [grams] is a minimum.
  bool get incomplete => foods.isNotEmpty || quickAddEntries.isNotEmpty;

  /// True when the grams, as [formatAmount] shows them, are above the Sugar Target [limit].
  bool isOver(int limit) => (grams < 10 ? grams : grams.round()) > limit;
}

SugarTotal sugarOf(Iterable<FoodLogEntry> entries) {
  final missing = entries.where((e) => e.per100g[Nutrient.sugarG] == null).toList();
  final foods = <Object, FoodLogEntry>{};
  for (final e in missing) {
    // A deleted Food has no id left; its logged name stands for it.
    if (!e.isQuickAdd) foods.putIfAbsent(e.foodId ?? (e.foodName, e.source), () => e);
  }
  return SugarTotal(entries.fold(0.0, (t, e) => t + (e.amount(Nutrient.sugarG) ?? 0)), foods.values.toList(),
      missing.where((e) => e.isQuickAdd).toList());
}

/// Food stats of sugar over a day, week or month.
class SugarStats {
  const SugarStats(this.days, this.limit);

  /// Every day of the period; null when the day has no entry or is after today.
  final List<(DateTime, SugarTotal?)> days;

  /// The Sugar Target, in grams.
  final int limit;

  Iterable<SugarTotal> get _logged => days.map((d) => d.$2).nonNulls;

  /// Grams per day with an entry, also when its sugar is 0 g; null when no day has one.
  double? get average => _logged.isEmpty ? null : _logged.fold(0.0, (t, s) => t + s.grams) / _logged.length;

  /// The days over the Sugar Target.
  Set<DateTime> get overDays => {
        for (final (d, s) in days)
          if (s != null && s.isOver(limit)) d,
      };

  int get daysOver => overDays.length;

  /// Days with an entry that has no sugar value.
  int get daysIncomplete => _logged.where((s) => s.incomplete).length;
}
