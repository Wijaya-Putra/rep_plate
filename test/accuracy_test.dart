import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

final lunchTime = DateTime(2026, 12, 10, 12, 30);
final today = DateTime(2026, 12, 10);

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<FoodLogEntry> only() async => (await app.foodLog.entries(today)).single;

  test('a Food keeps its named Servings', () async {
    final tempe = await app.nutrition.addFood('Tempe goreng', FoodSource.label, {Nutrient.energyKcal: 350});
    await app.nutrition.addServing(tempe, '1 potong', 25, weighed: true);
    await app.nutrition.addServing(tempe, '1 piring', 120, weighed: false);
    final servings = await app.nutrition.servings(tempe);
    expect([for (final s in servings) (s.name, s.grams, s.weighed)],
        [('1 piring', 120, false), ('1 potong', 25, true)]);
  });

  test('logging 2 Servings logs their grams and shows the Serving', () async {
    final tempe = await app.nutrition.addFood('Tempe goreng', FoodSource.label, {Nutrient.energyKcal: 350});
    final potong = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: true);
    await app.foodLog.logServing(tempe, potong, count: 2, at: lunchTime, slot: MealSlot.lunch);

    final e = await only();
    expect(e.grams, 50);
    expect(e.amount(Nutrient.energyKcal), 175);
    expect(e.amountText, '2 × 1 potong (50 g)');
  });

  group('Accuracy Level', () {
    Future<Accuracy> accuracyOf(FoodSource source, {String? serving, bool weighed = true}) async {
      final food = await app.nutrition.addFood('Food', source, {Nutrient.energyKcal: 100});
      if (serving == null) {
        await app.foodLog.log(food, grams: 100, at: lunchTime, slot: MealSlot.lunch);
      } else {
        final s = await app.nutrition.addServing(food, serving, 30, weighed: weighed);
        await app.foodLog.logServing(food, s, count: 1, at: lunchTime, slot: MealSlot.lunch);
      }
      return (await only()).accuracy;
    }

    test('label values in grams are High', () async {
      final a = await accuracyOf(FoodSource.label);
      expect((a.level, a.reason), (AccuracyLevel.high, 'Good values, weighed amount'));
    });

    test('label values with a weighed Serving are High', () async {
      expect((await accuracyOf(FoodSource.label, serving: '1 potong')).level, AccuracyLevel.high);
    });

    test('label values with a guessed Serving are Medium', () async {
      final a = await accuracyOf(FoodSource.label, serving: '1 piring', weighed: false);
      expect((a.level, a.reason), (AccuracyLevel.medium, 'Good values, guessed Serving'));
    });

    test('estimated values in grams are Medium', () async {
      final a = await accuracyOf(FoodSource.estimate);
      expect((a.level, a.reason), (AccuracyLevel.medium, 'Estimated values, weighed amount'));
    });

    test('estimated values with a weighed Serving are Medium', () async {
      expect((await accuracyOf(FoodSource.estimate, serving: '1 potong')).level, AccuracyLevel.medium);
    });

    test('estimated values with a guessed Serving are Low', () async {
      final a = await accuracyOf(FoodSource.estimate, serving: '1 piring', weighed: false);
      expect((a.level, a.reason), (AccuracyLevel.low, 'Estimated values, guessed amount'));
    });

    test('AI meal-photo values are Low, even when weighed', () async {
      final a = await accuracyOf(FoodSource.mealPhoto);
      expect((a.level, a.reason), (AccuracyLevel.low, 'AI meal-photo estimate'));
    });
  });

  test('the day line shows the share of calories from High-accuracy entries', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 1628});
    final tempe = await app.nutrition.addFood('Tempe', FoodSource.estimate, {Nutrient.energyKcal: 222});
    final noEnergy = await app.nutrition.addFood('Teh', FoodSource.estimate, {});
    await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: MealSlot.lunch);
    await app.foodLog.log(tempe, grams: 100, at: lunchTime, slot: MealSlot.lunch);
    await app.foodLog.log(noEnergy, grams: 200, at: lunchTime, slot: MealSlot.lunch);
    // 1628 of 1850 kcal = 88 %
    expect(await app.foodLog.dayLine(today), '1,850 kcal · 88 % from High-accuracy entries');
  });

  test('a day with no calories has no share', () async {
    expect(await app.foodLog.dayLine(today), '0 kcal');
  });

  test('changing the grams of a Serving entry makes it a weighed amount', () async {
    final tempe = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 350});
    final piring = await app.nutrition.addServing(tempe, '1 piring', 120, weighed: false);
    final id = await app.foodLog.logServing(tempe, piring, count: 1, at: lunchTime, slot: MealSlot.lunch);

    await app.foodLog.update(id, grams: 120, at: lunchTime, slot: MealSlot.dinner);
    expect((await only()).accuracy.level, AccuracyLevel.medium, reason: 'same grams: still the guessed Serving');

    await app.foodLog.update(id, grams: 95, at: lunchTime, slot: MealSlot.dinner);
    final e = await only();
    expect((e.accuracy.level, e.amountText), (AccuracyLevel.high, '95 g'));
  });

  test('an entry logged before the upgrade still shows, as a weighed amount', () async {
    final nutrientCols = [for (final n in Nutrient.values) '${n.column} REAL'].join(', ');
    final old = AppLayer(AppDatabase(NativeDatabase.memory(setup: (db) {
      db.execute('CREATE TABLE food_log_entries (id INTEGER PRIMARY KEY AUTOINCREMENT, food_id INTEGER, '
          'food_name TEXT NOT NULL, source INTEGER NOT NULL, grams REAL NOT NULL, '
          'eaten_at INTEGER NOT NULL, slot INTEGER NOT NULL, $nutrientCols);');
      db.execute('INSERT INTO food_log_entries (food_name, source, grams, eaten_at, slot, energy_kcal) '
          "VALUES ('Nasi', 0, 200, ${lunchTime.millisecondsSinceEpoch ~/ 1000}, 1, 180);");
      db.execute('PRAGMA user_version = 3;');
    })));
    final e = (await old.foodLog.entries(today)).single;
    expect((e.amountText, e.accuracy.level), ('200 g', AccuracyLevel.high));
    expect(await old.foodLog.dayLine(today), '360 kcal · 100 % from High-accuracy entries');
    await old.close();
  });

  test('deleting a Serving entry removes it', () async {
    final tempe = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 350});
    final potong = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: true);
    final id = await app.foodLog.logServing(tempe, potong, count: 1, at: lunchTime, slot: MealSlot.lunch);
    await app.foodLog.delete(id);
    expect(await app.foodLog.entries(today), isEmpty);
  });
}
