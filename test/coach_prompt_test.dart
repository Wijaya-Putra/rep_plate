import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class FakeClock implements Clock {
  FakeClock(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;

  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: FakeClock(DateTime(2026, 12, 13, 19)));
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
  });
  tearDown(() => app.close());

  test('the coach prompt holds the Goal and every number of the Weekly Review', () async {
    final food = await app.nutrition.addFood('Rice', FoodSource.label,
        {Nutrient.energyKcal: 130, Nutrient.proteinG: 2.7, Nutrient.ironMg: 1});
    await app.foodLog.log(food, grams: 200, at: DateTime(2026, 12, 7, 12), slot: 0);
    await app.review.logWeight(82.0, date: DateTime(2026, 12, 6));
    await app.review.logWeight(80.0, date: DateTime(2026, 12, 13));

    final r = await app.weeklyReview.current();
    final p = await app.coachPrompt.text();

    expect(p, contains('lose'));
    expect(p, contains('0.5 kg per week'));
    expect(p, contains('2026-12-07'));
    for (final v in [
      '${r.workouts}', '${r.volumeKg.round()} kg', '${r.loggedDays}', '${r.calorieTarget} kcal',
      '${(r.highAccuracyShare! * 100).round()} %', '${r.trendChangeKg!.toStringAsFixed(1)} kg',
    ]) {
      expect(p, contains(v));
    }
    for (final e in r.averages.entries) {
      expect(p, contains('${e.key.label}: ${e.value.toStringAsFixed(1)} ${e.key.unit}'));
    }
  });

  test('an empty week says N/A and still prompts', () async {
    final p = await app.coachPrompt.text();
    expect(p, contains('N/A'));
    expect(p, contains('Workouts: 0'));
  });
}
