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
}
