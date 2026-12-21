import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  late AppLayer app;
  late Map<String, int> slot;
  late Food rice, mystery;
  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    slot = {for (final s in await app.foodLog.mealSlots()) s.name: s.id};
    rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
    mystery = await app.nutrition.addFood('Mystery', FoodSource.label, {Nutrient.proteinG: 5});
    final log = app.foodLog;
    await log.log(rice, grams: 100, at: DateTime(2026, 12, 9, 8), slot: slot['Breakfast']!); // Wed
    await log.log(rice, grams: 50, at: DateTime(2026, 12, 9, 12), slot: slot['Lunch']!);
    await log.log(mystery, grams: 100, at: DateTime(2026, 12, 9, 13), slot: slot['Lunch']!); // N/A kcal
    await log.log(rice, grams: 200, at: DateTime(2026, 12, 7, 8), slot: slot['Breakfast']!); // Mon
    await log.log(rice, grams: 100, at: DateTime(2026, 12, 6, 8), slot: slot['Lunch']!); // Sun, prior week
    await log.log(rice, grams: 100, at: DateTime(2026, 11, 30, 8), slot: slot['Lunch']!); // prior month
  });
  tearDown(() => app.close());

  Future<List<String>> stats(FoodPeriod p) async => [
        for (final (s, kcal) in await app.foodLog.kcalBySlot(p, DateTime(2026, 12, 9, 20)))
          '${s.name}: ${kcal.round()}'
      ];

  test('kcal per Meal Slot: day, week (Mon-Sun) and month; N/A leaves out; ranked high to low', () async {
    expect(await stats(FoodPeriod.day), ['Breakfast: 200', 'Lunch: 100']);
    expect(await stats(FoodPeriod.week), ['Breakfast: 600', 'Lunch: 100']);
    expect(await stats(FoodPeriod.month), ['Breakfast: 600', 'Lunch: 300']);
  });

  test('agrees with Daily totals', () async {
    final total = (await app.foodLog.kcalBySlot(FoodPeriod.day, DateTime(2026, 12, 9))).fold(0.0, (s, e) => s + e.$2);
    expect((await app.foodLog.dayTotals(DateTime(2026, 12, 9)))[Nutrient.energyKcal].toString(), startsWith('${total.round()} kcal'));
  });

  test('renamed Meal Slot shows new name; removed slot entries show under the target', () async {
    await app.foodLog.renameMealSlot(slot['Breakfast']!, 'Brunch');
    await app.foodLog.removeMealSlot(slot['Lunch']!, moveTo: slot['Breakfast']!);
    expect(await stats(FoodPeriod.month), ['Brunch: 900']);
  });

  test('counts the entries with N/A energy that the stats leave out', () async {
    expect(await app.foodLog.naEnergyCount(FoodPeriod.day, DateTime(2026, 12, 9)), 1);
    expect(await app.foodLog.naEnergyCount(FoodPeriod.day, DateTime(2026, 12, 7)), 0);
    expect(await app.foodLog.naEnergyCount(FoodPeriod.month, DateTime(2026, 12, 1)), 1);
  });

  test('kcal per day: one value for each day of the period, N/A left out', () async {
    final week = await app.foodLog.kcalByDay(FoodPeriod.week, DateTime(2026, 12, 9));
    expect([for (final (d, k) in week) '${d.day}:${k.round()}'], ['7:400', '8:0', '9:300', '10:0', '11:0', '12:0', '13:0']);
    expect(await app.foodLog.kcalByDay(FoodPeriod.day, DateTime(2026, 12, 9)), [(DateTime(2026, 12, 9), 300.0)]);
    expect((await app.foodLog.kcalByDay(FoodPeriod.month, DateTime(2026, 12, 9))).length, 31);
  });

  group('month stats', () {
    final today = DateTime(2026, 12, 10);
    Future<int> profile() async {
      await app.saveProfile(const Profile(
          sex: Sex.male,
          ageYears: 30,
          heightCm: 175,
          weightKg: 80,
          activity: ActivityLevel.sedentary,
          goal: Goal.maintain,
          rateKgPerWeek: 0));
      return (await app.calorieTarget())!;
    }

    Future<void> eat(int day, double kcal) =>
        app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: kcal}, at: DateTime(2026, 11, day, 12), slot: 0);

    test('daily average, days logged and weekly averages clipped to the month', () async {
      await eat(1, 1000); // Sun: a week of its own with a Monday start
      await eat(2, 1000);
      await eat(3, 3000);
      await eat(3, 1000);
      // 30 Nov already has 200 kcal of rice.
      final m = await app.foodMonth(DateTime(2026, 11, 15), today: today);
      expect((m.daysLogged, m.days), (4, 30));
      expect(m.dailyAverage, (1000 + 1000 + 4000 + 200) / 4);
      expect([for (final (d, k) in m.weeks) (d.day, k)],
          [(1, 1000.0), (2, 2500.0), (9, null), (16, null), (23, null), (30, 200.0)]);
      expect((m.underTarget, m.over), (null, null)); // no profile: no Calorie Target

      await app.settings.save(weekStartDay: DateTime.sunday);
      final sunday = await app.foodMonth(DateTime(2026, 11), today: today);
      expect([for (final (d, _) in sunday.weeks) d.day], [1, 8, 15, 22, 29]);
      expect((await app.foodMonth(today, today: today)).days, 10); // the current month counts up to today
    });

    test('Under target, Over and Best streak use Calorie Target + Calories Burnt', () async {
      final target = (await profile()).toDouble();
      await eat(2, target); // exactly 0 kcal left: not over
      await eat(3, target + 300); // over, but the Workout below covers it
      await eat(4, target + 1); // over
      await eat(5, 100);
      await eat(7, 100); // day 6 has no entry: the run ends
      await eat(8, 100);
      final w = await app.workoutLog.startWorkout();
      await app.workoutLog.finishWorkout(w);
      await app.workoutLog.editWorkout(w, startedAt: DateTime(2026, 11, 3, 18), duration: const Duration(hours: 1));
      await app.workoutLog.setCaloriesBurnt(w, 300);

      final m = await app.foodMonth(DateTime(2026, 11), today: today);
      expect((m.underTarget, m.over), (6, 1)); // and 30 Nov
      expect(m.bestStreak, 2);

      // The switch takes Calories Burnt out of the calories left; the stored value stays.
      await app.settings.save(addBurntToLeft: false);
      final off = await app.foodMonth(DateTime(2026, 11), today: today);
      expect((off.underTarget, off.over), (5, 2));
      expect(await app.trainingStats.caloriesBurntOn(DateTime(2026, 11, 3)), 300);
      await app.settings.save(addBurntToLeft: true);
      final on = await app.foodMonth(DateTime(2026, 11), today: today);
      expect((on.underTarget, on.over), (6, 1));
    });
  });
}
