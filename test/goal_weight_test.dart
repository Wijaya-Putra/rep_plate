import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

Profile p(Goal goal, {double? goalWeightKg, double rate = 0.5}) => Profile(
    sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80, activity: ActivityLevel.moderate,
    goal: goal, rateKgPerWeek: rate, goalWeightKg: goalWeightKg);

void main() {
  test('Lose needs a lower Goal Weight, Gain a higher one, Maintain has none', () {
    expect(goalWeightError(Goal.lose, 80, 75), isNull);
    expect(goalWeightError(Goal.lose, 80, 85), 'For Lose, Goal Weight must be below your weight of 80 kg');
    expect(goalWeightError(Goal.lose, 80, 80), isNotNull);
    expect(goalWeightError(Goal.gain, 80, 85), isNull);
    expect(goalWeightError(Goal.gain, 80, 75), 'For Gain, Goal Weight must be above your weight of 80 kg');
    expect(goalWeightError(Goal.maintain, 80, 75), isNotNull);
  });

  // Worked by hand: 5 kg at 0.5 kg per week = 10 weeks = 70 days.
  test('finish date from weight, Goal Weight and rate', () {
    expect(finishDate(p(Goal.lose, goalWeightKg: 75), DateTime(2026, 1, 1)), DateTime(2026, 3, 12));
    expect(finishDate(p(Goal.gain, goalWeightKg: 81, rate: 0.25), DateTime(2026, 1, 1)), DateTime(2026, 1, 29));
    expect(finishDate(p(Goal.lose), DateTime(2026, 1, 1)), isNull);
    expect(finishDate(p(Goal.maintain), DateTime(2026, 1, 1)), isNull);
  });

  test('Goal Weight is stored, and the Calorie Target does not change', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    await app.saveProfile(p(Goal.lose));
    final before = await app.calorieTarget();
    await app.saveProfile(p(Goal.lose, goalWeightKg: 70));
    expect((await app.profile())!.goalWeightKg, 70);
    expect(await app.calorieTarget(), before);
    await app.close();
  });

  test('the Goal Weight is checked against the newest Weight Entry, not the profile weight', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    await app.review.logWeight(77.9, date: DateTime(2026, 12, 1));
    // 79 is below the profile weight of 80 but above the real weight of 77.9.
    await expectLater(app.saveProfile(p(Goal.lose, goalWeightKg: 79)), throwsArgumentError);
    await app.saveProfile(p(Goal.lose, goalWeightKg: 77));
    expect((await app.profile())!.goalWeightKg, 77);
    expect(finishDate(p(Goal.lose, goalWeightKg: 75).withWeight(77.5), DateTime(2026, 1, 1)), DateTime(2026, 2, 5));
    await app.close();
  });

  test('a wrong-side Goal Weight is refused; Maintain stores none', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    await expectLater(app.saveProfile(p(Goal.lose, goalWeightKg: 90)), throwsArgumentError);
    await app.saveProfile(p(Goal.maintain, goalWeightKg: 90, rate: 0));
    expect((await app.profile())!.goalWeightKg, isNull);
    await app.close();
  });
}
