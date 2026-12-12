import '../food_log/food_log.dart';
import '../nutrition/nutrients.dart';
import '../targets.dart';
import '../targets/targets.dart';
import 'review.dart';

class TargetSuggestion {
  const TargetSuggestion(this.energyUse, this.kcal);

  /// Estimated energy use in kcal per day.
  final double energyUse;

  /// The suggested Calorie Target.
  final int kcal;
}

/// Suggests a new Calorie Target from the last 14 days. Only [confirm] changes the target.
class AdaptiveTarget {
  AdaptiveTarget(this._clock, this._review, this._foodLog, this._targets, this._profile);

  final Clock _clock;
  final Review _review;
  final FoodLog _foodLog;
  final Targets _targets;
  final Future<Profile?> Function() _profile;

  static const _window = 14;
  static const _minLoggedDays = 12; // 80 % of 14, rounded up

  // shortcut: a rejection lives in memory only, so the same suggestion can return after restart.
  int? _rejectedKcal;

  Future<TargetSuggestion?> suggestion() async {
    final p = await _profile();
    if (p == null) return null;
    final now = _clock.now();
    final first = DateTime(now.year, now.month, now.day - (_window - 1));

    var loggedDays = 0;
    var kcal = 0.0;
    for (var i = 0; i < _window; i++) {
      final entries = await _foodLog.entries(DateTime(first.year, first.month, first.day + i));
      if (entries.isEmpty) continue;
      loggedDays++;
      kcal += entries.fold(0.0, (s, e) => s + (e.amount(Nutrient.energyKcal) ?? 0));
    }
    if (loggedDays < _minLoggedDays) return null;

    final trend = (await _review.weightTrend()).where((t) => !t.date.isBefore(first)).toList();
    if (trend.length < 2) return null;
    final days = trend.last.date.difference(trend.first.date).inDays;
    if (days < _window - 1) return null;

    final use = kcal / loggedDays - (trend.last.kg - trend.first.kg) * kcalPerKg / days;
    final target = p.calorieTargetFor(use);
    final current = (await _targets.today())?.kcal;
    if (current == null || target == current || target == _rejectedKcal) return null;
    return TargetSuggestion(use, target);
  }

  Future<void> confirm() async {
    final s = await suggestion();
    if (s != null) await _targets.override(Target.kcal, s.kcal);
  }

  Future<void> reject() async => _rejectedKcal = (await suggestion())?.kcal;
}
