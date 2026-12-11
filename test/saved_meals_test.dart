import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  final day = DateTime(2026, 12, 10);
  final noon = DateTime(2026, 12, 10, 12);

  test('logging a Saved Meal makes one editable entry per Food, each with its own Accuracy Level', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final egg = await app.nutrition.addFood('Telur', FoodSource.estimate, {Nutrient.energyKcal: 150});
    final id = await app.savedMeals.create('Breakfast', [(rice.id, 100), (egg.id, 50)]);

    await app.savedMeals.log(id, at: noon, slot: 0);

    final entries = await app.foodLog.entries(day);
    expect([for (final e in entries) (e.foodName, e.grams)], [('Nasi', 100.0), ('Telur', 50.0)]);
    expect([for (final e in entries) e.accuracy.level], [AccuracyLevel.high, AccuracyLevel.medium]);

    await app.foodLog.update(entries.last.id, grams: 100, at: noon, slot: 0);
    expect((await app.foodLog.dayTotals(day))[Nutrient.energyKcal].toString(), '330 kcal');
    expect((await app.savedMeals.all()).single.items.last.grams, 50);
  });

  test('edit replaces name and items, delete removes the meal but not logged entries', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    final id = await app.savedMeals.create('A', [(rice.id, 100)]);
    await app.savedMeals.update(id, 'B', [(egg.id, 60)]);

    final meal = (await app.savedMeals.all()).single;
    expect((meal.name, meal.items.single.food.name, meal.items.single.grams), ('B', 'Telur', 60.0));

    await app.savedMeals.log(id, at: noon, slot: 0);
    await app.savedMeals.delete(id);
    expect(await app.savedMeals.all(), isEmpty);
    expect(await app.foodLog.entries(day), hasLength(1));
  });
}
