import '../review/weekly_review.dart';
import '../targets.dart';

/// The AI coach prompt: the Goal and the Weekly Review numbers, as text to paste into an AI chat.
class CoachPrompt {
  CoachPrompt(this._profile, this._review);

  final Future<Profile?> Function() _profile;
  final WeeklyReview _review;

  Future<String> text() async {
    final p = await _profile();
    final r = await _review.current();
    final d = r.start;
    String n(num? v, String unit, [int digits = 1]) => v == null ? 'N/A' : '${v.toStringAsFixed(digits)} $unit';
    final goal = p == null
        ? 'not set'
        : p.goal == Goal.maintain ? 'maintain weight' : '${p.goal.name} weight, ${p.rateKgPerWeek} kg per week';
    return '''
You are my fitness and nutrition coach. Review my last week and give me 3 concrete changes for next week.
Goal: $goal
Week starting ${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} (7 days):
Workouts: ${r.workouts}
Training volume: ${r.volumeKg.round()} kg
Days with food logged: ${r.loggedDays}
Calorie target: ${n(r.calorieTarget, 'kcal', 0)}
Weight trend change: ${n(r.trendChangeKg, 'kg')}
Energy from High-accuracy entries: ${r.highAccuracyShare == null ? 'N/A' : '${(r.highAccuracyShare! * 100).round()} %'}
Average daily intake:
${r.averages.isEmpty ? 'N/A' : r.averages.entries.map((e) => '- ${e.key.label}: ${n(e.value, e.key.unit)}').join('\n')}''';
  }
}
