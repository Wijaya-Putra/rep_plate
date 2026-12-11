import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

final yesterday = DateTime(2026, 12, 9);
final today = DateTime(2026, 12, 10);

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<Food> riceLoggedYesterday() async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    await app.foodLog.log(rice, grams: 200, at: DateTime(2026, 12, 9, 12), slot: 1);
    return rice;
  }

  test('editing a Food without "apply to past entries" keeps past totals', () async {
    final rice = await riceLoggedYesterday();
    await app.foodLog.editFood(rice.id, 'Nasi putih', FoodSource.estimate,
        {Nutrient.energyKcal: 130, Nutrient.proteinG: 2.5}, applyToPastEntries: false);

    expect((await app.foodLog.dayTotals(yesterday))[Nutrient.energyKcal].toString(), '360 kcal');
    expect((await app.foodLog.entries(yesterday)).single.foodName, 'Nasi');
    final food = (await app.nutrition.foods()).single;
    expect((food.name, food.source), ('Nasi putih', FoodSource.estimate));
    expect(food.per100g, {Nutrient.energyKcal: 130.0, Nutrient.proteinG: 2.5});
  });

  test('editing a Food with "apply to past entries" changes only its past entries', () async {
    final rice = await riceLoggedYesterday();
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    await app.foodLog.log(egg, grams: 50, at: DateTime(2026, 12, 9, 7), slot: 0);

    await app.foodLog.editFood(rice.id, 'Nasi putih', FoodSource.label,
        {Nutrient.energyKcal: 130, Nutrient.proteinG: 2.5}, applyToPastEntries: true);

    final totals = await app.foodLog.dayTotals(yesterday);
    // 260 + 75
    expect(totals[Nutrient.energyKcal].toString(), '335 kcal');
    expect(totals[Nutrient.proteinG].toString(), '5 g · 1 N/A');
    expect([for (final e in await app.foodLog.entries(yesterday)) e.foodName], ['Telur', 'Nasi putih']);
  });

  test('a value removed in the edit becomes N/A in past entries', () async {
    final rice = await riceLoggedYesterday();
    await app.foodLog.editFood(rice.id, 'Nasi', FoodSource.label, {}, applyToPastEntries: true);
    expect((await app.foodLog.dayTotals(yesterday))[Nutrient.energyKcal].toString(), 'N/A');
  });

  test('recent Foods are the last eaten Foods, newest first, each once', () async {
    final rice = await riceLoggedYesterday();
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    await app.nutrition.addFood('Never logged', FoodSource.label, {});
    await app.foodLog.log(egg, grams: 50, at: DateTime(2026, 12, 10, 7), slot: 0);
    await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 8, 12), slot: 1);

    expect([for (final f in await app.foodLog.recentFoods()) f.name], ['Telur', 'Nasi']);
    expect((await app.foodLog.recentFoods(limit: 1)).single.per100g, {Nutrient.energyKcal: 150.0});
  });

  test('copied entries keep their Meal Slot, time and values, and get the new date', () async {
    final rice = await riceLoggedYesterday();
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    await app.foodLog.log(egg, grams: 50, at: DateTime(2026, 12, 9, 7, 15), slot: 0);
    // Today already has an entry: copying adds, it does not replace.
    await app.foodLog.log(egg, grams: 100, at: DateTime(2026, 12, 10, 20), slot: 2);

    await app.foodLog.copyDay(from: yesterday, to: today);

    final copied = await app.foodLog.entries(today);
    expect([for (final e in copied) (e.foodName, e.grams, e.at, e.slotId)], [
      ('Telur', 50, DateTime(2026, 12, 10, 7, 15), 0),
      ('Nasi', 200, DateTime(2026, 12, 10, 12), 1),
      ('Telur', 100, DateTime(2026, 12, 10, 20), 2),
    ]);
    // 75 + 360 + 150
    expect((await app.foodLog.dayTotals(today))[Nutrient.energyKcal].toString(), '585 kcal');
    expect(await app.foodLog.entries(yesterday), hasLength(2));
    // A copy is a new entry of the same Food: "apply to past entries" reaches it too.
    await app.foodLog.editFood(rice.id, 'Nasi', FoodSource.label, {Nutrient.energyKcal: 100},
        applyToPastEntries: true);
    expect((await app.foodLog.dayTotals(today))[Nutrient.energyKcal].toString(), '425 kcal');
  });

  test('a copied Serving entry keeps its Serving and Accuracy Level', () async {
    final tempe = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 350});
    final potong = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: false);
    await app.foodLog.logServing(tempe, potong, count: 2, at: DateTime(2026, 12, 9, 12), slot: 1);

    await app.foodLog.copyDay(from: yesterday, to: today);

    final copy = (await app.foodLog.entries(today)).single;
    final original = (await app.foodLog.entries(yesterday)).single;
    expect((copy.amountText, copy.accuracy.level), (original.amountText, original.accuracy.level));
  });
}
