import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

final at = DateTime(2026, 12, 10, 12, 30);

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<Food> food(String n, Nutrients v, [FoodSource s = FoodSource.label]) => app.nutrition.addFood(n, s, v);

  test('nutrition per 100 g is ingredient totals / cooked weight x 100', () async {
    final rice = await food('Nasi', {Nutrient.energyKcal: 130, Nutrient.proteinG: 3});
    final oil = await food('Minyak', {Nutrient.energyKcal: 900, Nutrient.proteinG: 0});
    final r = await app.recipes.create('Nasi goreng', [(food: rice, grams: 400), (food: oil, grams: 20)], 360);
    expect(r.per100g[Nutrient.energyKcal], closeTo((520 + 180) / 360 * 100, 1e-9));
    expect(r.per100g[Nutrient.proteinG], closeTo(12 / 360 * 100, 1e-9));
  });

  test('a nutrient N/A in any ingredient is N/A for the Recipe', () async {
    final a = await food('A', {Nutrient.energyKcal: 100, Nutrient.sodiumMg: 5});
    final b = await food('B', {Nutrient.energyKcal: 100});
    final r = await app.recipes.create('R', [(food: a, grams: 100), (food: b, grams: 100)], 200);
    expect(r.per100g.containsKey(Nutrient.sodiumMg), isFalse);
    expect(r.per100g[Nutrient.energyKcal], 100);
  });

  test('a weighed portion of a Recipe of good Foods is High', () async {
    final a = await food('A', {Nutrient.energyKcal: 100});
    final r = await app.recipes.create('R', [(food: a, grams: 100)], 80);
    await app.foodLog.log(r, grams: 150, at: at, slot: 1);
    final e = (await app.foodLog.entries(DateTime(2026, 12, 10))).single;
    expect(e.accuracy.level, AccuracyLevel.high);
    expect(e.amount(Nutrient.energyKcal), closeTo(187.5, 1e-9));
  });

  test('a Recipe with an estimated ingredient is not High', () async {
    final a = await food('A', {Nutrient.energyKcal: 100}, FoodSource.estimate);
    final r = await app.recipes.create('R', [(food: a, grams: 100)], 80);
    await app.foodLog.log(r, grams: 150, at: at, slot: 1);
    expect((await app.foodLog.entries(DateTime(2026, 12, 10))).single.accuracy.level, AccuracyLevel.medium);
  });

  test('editing ingredients and cooked weight updates the Recipe Food only for new logs', () async {
    final a = await food('A', {Nutrient.energyKcal: 100});
    final b = await food('B', {Nutrient.energyKcal: 200});
    final r = await app.recipes.create('R', [(food: a, grams: 100)], 100);
    await app.foodLog.log(r, grams: 100, at: at, slot: 1);

    final edited = await app.recipes.update(r, 'R2', [(food: a, grams: 100), (food: b, grams: 100)], 200);
    expect(edited.per100g[Nutrient.energyKcal], 150);
    final saved = await app.recipes.of(edited);
    expect(saved!.cookedGrams, 200);
    expect([for (final i in saved.ingredients) (i.food.name, i.grams)], [('A', 100.0), ('B', 100.0)]);
    expect((await app.nutrition.foods()).firstWhere((f) => f.id == r.id).name, 'R2');
    expect((await app.foodLog.entries(DateTime(2026, 12, 10))).single.amount(Nutrient.energyKcal), 100);
  });
}
