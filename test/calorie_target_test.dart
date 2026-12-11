import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

AppLayer memoryApp() => AppLayer(AppDatabase(NativeDatabase.memory()));

void main() {
  test('no Calorie Target before a profile exists', () async {
    final app = memoryApp();
    expect(await app.calorieTarget(), isNull);
    await app.close();
  });

  // Expected values worked by hand: BMR (Mifflin-St Jeor) × factor ± rate × 1100.
  test('Calorie Target for known profiles', () async {
    final cases = <(Profile, int)>[
      // 10·80 + 6.25·180 − 5·30 + 5 = 1780; × 1.55 = 2759; − 550 = 2209
      (
        const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
            activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5),
        2209
      ),
      // 10·60 + 6.25·165 − 5·25 − 161 = 1345.25; × 1.2 = 1614.3
      (
        const Profile(sex: Sex.female, ageYears: 25, heightCm: 165, weightKg: 60,
            activity: ActivityLevel.sedentary, goal: Goal.maintain, rateKgPerWeek: 0),
        1614
      ),
      // 1345.25 × 1.725 = 2320.56; + 275 = 2595.56
      (
        const Profile(sex: Sex.female, ageYears: 25, heightCm: 165, weightKg: 60,
            activity: ActivityLevel.active, goal: Goal.gain, rateKgPerWeek: 0.25),
        2596
      ),
    ];
    for (final (profile, expected) in cases) {
      final app = memoryApp();
      await app.saveProfile(profile);
      expect(await app.calorieTarget(), expected, reason: '$profile');
      await app.close();
    }
  });

  test('Maintain ignores the rate', () async {
    final app = memoryApp();
    await app.saveProfile(const Profile(sex: Sex.female, ageYears: 25, heightCm: 165,
        weightKg: 60, activity: ActivityLevel.sedentary, goal: Goal.maintain, rateKgPerWeek: 0.5));
    expect(await app.calorieTarget(), 1614);
    await app.close();
  });

  test('profile and Goal survive an app restart', () async {
    final dir = await Directory.systemTemp.createTemp('rep_plate');
    final file = File('${dir.path}/db.sqlite');
    const profile = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5);

    final first = AppLayer(AppDatabase(NativeDatabase(file)));
    await first.saveProfile(profile);
    await first.close();

    final second = AppLayer(AppDatabase(NativeDatabase(file)));
    expect(await second.profile(), profile);
    expect(await second.calorieTarget(), 2209);
    await second.close();
    await dir.delete(recursive: true);
  });

  test('saving again replaces the profile', () async {
    final app = memoryApp();
    await app.saveProfile(const Profile(sex: Sex.female, ageYears: 25, heightCm: 165,
        weightKg: 60, activity: ActivityLevel.sedentary, goal: Goal.maintain, rateKgPerWeek: 0));
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180,
        weightKg: 80, activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
    expect(await app.calorieTarget(), 2209);
    await app.close();
  });

  test('Goal summary names the Goal, rate and Calorie Target', () {
    const lose = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5);
    expect(lose.goalSummary, 'Lose 0.5 kg per week · 2209 kcal per day');
    const keep = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.maintain, rateKgPerWeek: 0);
    expect(keep.goalSummary, 'Maintain · ${keep.calorieTarget} kcal per day');
  });
}
