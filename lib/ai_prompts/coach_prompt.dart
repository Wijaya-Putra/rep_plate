import '../format.dart';
import '../review/weekly_review.dart';
import '../targets.dart';

/// The AI coach prompt: the Goal and the Weekly Review numbers, as text to paste into an AI chat.
class CoachPrompt {
  CoachPrompt(this._profile);

  final Future<Profile?> Function() _profile;

  /// The prompt for [r], the review the user sees.
  Future<String> text(WeeklyReviewResult r) async {
    final p = await _profile();
    final d = r.start;
    String n(num? v, String unit, [int digits = 1]) => v == null ? 'N/A' : '${v.toStringAsFixed(digits)} $unit';
    final goal = p == null
        ? 'not set'
        : p.goal == Goal.maintain ? 'maintain weight' : '${p.goal.name} weight, ${p.rateKgPerWeek} kg per week';
    final goalWeight = p?.goalWeightKg == null ? 'not set' : n(p!.goalWeightKg, 'kg');
    final skipped = r.skipped.isEmpty
        ? ''
        : ' (on purpose, not forgotten)\n${r.skipped.map((s) => '- ${s.slot.name} × ${s.days.length}: ${s.days.map(isoDate).join(', ')}').join('\n')}';
    return '''
You are my fitness and nutrition coach. Review my week below. Suggest my next steps for next week: 3 concrete changes, most important first, each with a short reason from my numbers.
Goal: $goal
Goal Weight: $goalWeight
Week starting ${isoDate(d)} (7 days):
Workouts: ${r.workouts}
Training volume: ${r.volumeKg.round()} kg
Days with food logged: ${r.loggedDays}
Calorie target: ${n(r.calorieTarget, 'kcal', 0)}
Weight trend change: ${n(r.trendChangeKg, 'kg')}
Energy from High-accuracy entries: ${r.highAccuracyShare == null ? 'N/A' : '${(r.highAccuracyShare! * 100).round()} %'}
Skipped Meal Slots: ${r.skippedCount}$skipped
Average daily intake:
${r.averages.isEmpty ? 'N/A' : r.averages.entries.map((e) => '- ${e.key.label}: ${n(e.value, e.key.unit)}').join('\n')}''';
  }
}
