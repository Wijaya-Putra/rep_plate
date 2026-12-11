import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

AppLayer memoryApp() => AppLayer(AppDatabase(NativeDatabase.memory()));

// Calorie Target 2209 kcal (worked in calorie_target_test.dart).
const man80 = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
    activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5);

void main() {
  test('no targets before a profile exists', () async {
    final app = memoryApp();
    expect(await app.targets.today(), isNull);
    await app.close();
  });

  test('suggested ignores overrides', () async {
    final app = memoryApp();
    await app.saveProfile(man80);
    await app.targets.override(Target.kcal, 3000);
    expect((await app.targets.suggested())!.kcal, 2209);
    expect((await app.targets.today())!.kcal, 3000);
    await app.close();
  });

  test('default macro targets from the profile', () async {
    final app = memoryApp();
    await app.saveProfile(man80);
    final t = (await app.targets.today())!;
    expect(t.kcal, 2209);
    expect(t.proteinG, 160); // 2.0 × 80
    expect(t.fatG, 61); // 2209 × 0.25 / 9 = 61.4
    expect(t.carbsG, 254); // (2209 − 640 − 552.25) / 4 = 254.2
    await app.close();
  });

  test('defaults recompute when the profile weight changes', () async {
    final app = memoryApp();
    await app.saveProfile(man80);
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 70,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
    final t = (await app.targets.today())!;
    // BMR 1680 × 1.55 = 2604 − 550 = 2054
    expect(t.kcal, 2054);
    expect(t.proteinG, 140);
    expect(t.fatG, 57); // 2054 × 0.25 / 9 = 57.1
    expect(t.carbsG, 245); // (2054 − 560 − 513.5) / 4 = 245.1
    await app.close();
  });

  test('overrides replace defaults, the rest follow the overridden values', () async {
    final app = memoryApp();
    await app.saveProfile(man80);
    await app.targets.override(Target.kcal, 2000);
    await app.targets.override(Target.proteinG, 180);
    final t = (await app.targets.today())!;
    expect(t.kcal, 2000);
    expect(await app.calorieTarget(), 2000);
    expect(t.proteinG, 180);
    expect(t.fatG, 56); // 2000 × 0.25 / 9 = 55.6
    expect(t.carbsG, 195); // (2000 − 720 − 500) / 4
    expect(t.overridden, {Target.kcal, Target.proteinG});
    await app.close();
  });

  test('an overridden target ignores a weight change', () async {
    final app = memoryApp();
    await app.saveProfile(man80);
    await app.targets.override(Target.proteinG, 180);
    await app.targets.override(Target.fatG, 70);
    await app.targets.override(Target.carbsG, 200);
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 70,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
    final t = (await app.targets.today())!;
    expect(t.kcal, 2054);
    expect((t.proteinG, t.fatG, t.carbsG), (180, 70, 200));
    await app.close();
  });

  test('overrides survive a restart and reset to the default', () async {
    final dir = await Directory.systemTemp.createTemp('rep_plate');
    final file = File('${dir.path}/db.sqlite');

    final first = AppLayer(AppDatabase(NativeDatabase(file)));
    await first.saveProfile(man80);
    await first.targets.override(Target.kcal, 2000);
    await first.targets.override(Target.proteinG, 180);
    await first.close();

    final second = AppLayer(AppDatabase(NativeDatabase(file)));
    expect((await second.targets.today())!.proteinG, 180);
    await second.targets.override(Target.proteinG, null);
    final t = (await second.targets.today())!;
    expect(t.kcal, 2000);
    expect(t.proteinG, 160);
    expect(t.carbsG, 215); // (2000 − 640 − 500) / 4
    expect(t.overridden, {Target.kcal});
    await second.close();
    await dir.delete(recursive: true);
  });
}
