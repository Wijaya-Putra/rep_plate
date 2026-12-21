import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

AppLayer memoryApp() => AppLayer(AppDatabase(NativeDatabase.memory()));

final lunchTime = DateTime(2026, 12, 10, 12, 30);
final today = DateTime(2026, 12, 10);

void main() {
  late AppLayer app;
  late Map<String, int> slot;
  setUp(() async {
    app = memoryApp();
    slot = {for (final s in await app.foodLog.mealSlots()) s.name: s.id};
  });
  tearDown(() => app.close());

  test('a nutrient the user leaves empty is N/A, not 0', () async {
    final rice = await app.nutrition.addFood('Nasi putih', FoodSource.label,
        {Nutrient.energyKcal: 180, Nutrient.proteinG: 3});
    expect(rice.per100g[Nutrient.energyKcal], 180);
    expect(rice.per100g[Nutrient.sodiumMg], isNull);
    expect((await app.nutrition.foods()).single.per100g, rice.per100g);
  });

  test('logging grams scales the per-100 g values', () async {
    final rice = await app.nutrition.addFood('Nasi putih', FoodSource.label,
        {Nutrient.energyKcal: 180, Nutrient.proteinG: 3});
    await app.foodLog.log(rice, grams: 150, at: lunchTime, slot: slot['Lunch']!);

    final entry = (await app.foodLog.entries(today)).single;
    expect(entry.foodName, 'Nasi putih');
    expect(entry.grams, 150);
    expect(entry.slotId, slot['Lunch']);
    expect(entry.at, lunchTime);
    expect(entry.amount(Nutrient.energyKcal), 270);
    expect(entry.amount(Nutrient.proteinG), 4.5);
    expect(entry.amount(Nutrient.sodiumMg), isNull);
  });

  test('day totals leave out N/A values and show how many they left out', () async {
    final soup = await app.nutrition.addFood('Soto ayam', FoodSource.label,
        {Nutrient.energyKcal: 100, Nutrient.sodiumMg: 400, Nutrient.sugarG: 0});
    final banana = await app.nutrition.addFood('Pisang', FoodSource.estimate,
        {Nutrient.energyKcal: 90, Nutrient.sugarG: 12});
    final tempe = await app.nutrition.addFood('Tempe goreng', FoodSource.estimate,
        {Nutrient.energyKcal: 350});
    await app.foodLog.log(soup, grams: 300, at: lunchTime, slot: slot['Lunch']!);
    await app.foodLog.log(banana, grams: 100, at: DateTime(2026, 12, 10, 16), slot: slot['Snack']!);
    await app.foodLog.log(tempe, grams: 40, at: DateTime(2026, 12, 10, 19), slot: slot['Dinner']!);
    // Another day: never in today's totals.
    await app.foodLog.log(soup, grams: 1000, at: DateTime(2026, 12, 11, 0, 5), slot: slot['Snack']!);

    final totals = await app.foodLog.dayTotals(today);
    // 300 + 90 + 140
    expect(totals[Nutrient.energyKcal].toString(), '530 kcal');
    expect(totals[Nutrient.sodiumMg].toString(), '1,200 mg · 2 N/A');
    expect(totals[Nutrient.sodiumMg]!.sum, 1200);
    // A real 0 counts as a value: 0 + 12, and only tempe is N/A.
    expect(totals[Nutrient.sugarG].toString(), '12 g · 1 N/A');
    expect(totals[Nutrient.fiberG].toString(), 'N/A');
    // Optional nutrients show only when an entry has a value.
    expect(totals[Nutrient.ironMg]!.valueCount, 0);
  });

  test('an optional nutrient present in one entry is totalled', () async {
    final egg = await app.nutrition.addFood('Telur', FoodSource.label,
        {Nutrient.energyKcal: 150, Nutrient.ironMg: 2.5, Nutrient.cholesterolMg: 400});
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    await app.foodLog.log(egg, grams: 60, at: lunchTime, slot: slot['Breakfast']!);
    await app.foodLog.log(rice, grams: 200, at: lunchTime, slot: slot['Lunch']!);

    final totals = await app.foodLog.dayTotals(today);
    expect(totals[Nutrient.ironMg]!.valueCount, 1);
    expect(totals[Nutrient.ironMg].toString(), '1.5 mg · 1 N/A');
    expect(totals[Nutrient.cholesterolMg].toString(), '240 mg · 1 N/A');
  });

  test('the user can edit an entry; its nutrition copy stays as logged', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final id = await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: slot['Lunch']!);

    final dinner = DateTime(2026, 12, 10, 19, 15);
    await app.foodLog.update(id, grams: 250, at: dinner, slot: slot['Dinner']!);

    final entry = (await app.foodLog.entries(today)).single;
    expect((entry.grams, entry.at, entry.slotId), (250, dinner, slot['Dinner']));
    expect(entry.amount(Nutrient.energyKcal), 450);
    expect((await app.foodLog.dayTotals(today))[Nutrient.energyKcal].toString(), '450 kcal');
  });

  test('moving an entry to another date moves it out of the day', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final id = await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: slot['Lunch']!);
    await app.foodLog.update(id, grams: 100, at: DateTime(2026, 12, 9, 12), slot: slot['Lunch']!);
    expect(await app.foodLog.entries(today), isEmpty);
    expect(await app.foodLog.entries(DateTime(2026, 12, 9)), hasLength(1));
  });

  test('the user can delete an entry', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final keep = await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: slot['Lunch']!);
    final gone = await app.foodLog.log(rice, grams: 50, at: lunchTime, slot: slot['Snack']!);
    await app.foodLog.delete(gone);
    expect([for (final e in await app.foodLog.entries(today)) e.id], [keep]);
    expect((await app.foodLog.dayTotals(today))[Nutrient.energyKcal].toString(), '180 kcal');
  });

  test('screens are told when the Food Log changes', () async {
    var calls = 0;
    app.addListener(() => calls++);
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final id = await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: slot['Lunch']!);
    await app.foodLog.update(id, grams: 120, at: lunchTime, slot: slot['Lunch']!);
    await app.foodLog.delete(id);
    expect(calls, 4);
  });

  test('upgrading a schema v1 database keeps the profile and adds the Food Log', () async {
    // The schema v1 that is on the phone, with one profile. `setup` runs before Drift migrates.
    final upgraded = AppLayer(AppDatabase(NativeDatabase.memory(setup: (db) {
      db.execute('CREATE TABLE profiles (id INTEGER NOT NULL DEFAULT 1, sex INTEGER NOT NULL, '
          'age_years INTEGER NOT NULL, height_cm REAL NOT NULL, weight_kg REAL NOT NULL, '
          'activity INTEGER NOT NULL, goal INTEGER NOT NULL, rate_kg_per_week REAL NOT NULL, '
          'PRIMARY KEY (id));');
      db.execute('INSERT INTO profiles VALUES (1, 0, 30, 180, 80, 2, 0, 0.5);');
      db.execute('PRAGMA user_version = 1;');
    })));
    expect(await upgraded.calorieTarget(), 2209);
    final rice = await upgraded.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    await upgraded.foodLog.log(rice, grams: 100, at: lunchTime, slot: slot['Lunch']!);
    expect(await upgraded.foodLog.entries(today), hasLength(1));
    await upgraded.close();
  });

  test('a day with no entries totals 0 for core nutrients, with no N/A marker', () async {
    final totals = await app.foodLog.dayTotals(today);
    expect(totals[Nutrient.energyKcal].toString(), '0 kcal');
  });

  test('a Food to pick has the amount and time of its newest entry', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    await app.foodLog.log(rice, grams: 70, at: lunchTime, slot: slot['Lunch']!);
    final piring = await app.nutrition.addServing(rice, '1 piring', 200, weighed: true);
    final later = lunchTime.add(const Duration(hours: 1));
    await app.foodLog.logServing(rice, piring, count: 2, at: later, slot: slot['Lunch']!);
    // Entered last, but eaten first.
    await app.foodLog.log(rice, grams: 30, at: lunchTime, slot: slot['Lunch']!);

    final pick = (await app.foodLog.foodPicks()).single;
    expect((pick.grams, pick.serving?.name, pick.amountText, pick.kcal, pick.lastUsed), (400.0, '1 piring', '2 servings', 720.0, later));
  });

  test('a Food that was never logged is picked as its first Serving, else 100 g', () async {
    final geprek = await app.nutrition.addFood('Ayam geprek', FoodSource.estimate, {Nutrient.energyKcal: 240});
    await app.nutrition.addServing(geprek, '1 porsi', 200, weighed: false);
    await app.nutrition.addFood('Sate ayam', FoodSource.estimate, {});
    expect([for (final p in await app.foodLog.foodPicks()) (p.food.name, p.amountText, p.kcal, p.lastUsed)], [
      ('Ayam geprek', '1 serving', 480.0, null),
      ('Sate ayam', '100 g', null, null),
    ]);
  });

  test('a Food with a Usual portion is picked and logged as that portion, before its last amount and Servings', () async {
    final soto = await app.nutrition.addFood('Soto', FoodSource.label, {Nutrient.energyKcal: 100}, usualGrams: 85);
    await app.nutrition.addServing(soto, '1 mangkuk', 300, weighed: false);
    Future<(String, double, double?, DateTime?)> pick() async {
      final p = (await app.foodLog.foodPicks()).single;
      return (p.amountText, p.grams, p.kcal, p.lastUsed);
    }

    expect(await pick(), ('85 g', 85.0, 85.0, null));
    await app.foodLog.log(soto, grams: 250, at: lunchTime, slot: slot['Lunch']!);
    expect(await pick(), ('85 g', 85.0, 85.0, lunchTime));

    final id = await app.foodLog.logPick((await app.foodLog.foodPicks()).single, at: lunchTime, slot: slot['Dinner']!);
    expect((await app.foodLog.entries(today)).singleWhere((e) => e.id == id).amountText, '85 g');
  });

  test('logging a pick keeps its Serving; deleting the entry undoes the add', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    await app.nutrition.addServing(rice, '1 piring', 200, weighed: false);
    final id = await app.foodLog.logPick((await app.foodLog.foodPicks()).single, at: lunchTime, slot: slot['Dinner']!);
    final e = (await app.foodLog.entries(today)).single;
    expect((e.id, e.grams, e.serving?.name, e.slotId), (id, 200.0, '1 piring', slot['Dinner']));

    await app.foodLog.delete(id);
    expect(await app.foodLog.entries(today), isEmpty);
    expect((await app.foodLog.foodPicks()).single.lastUsed, isNull);
  });

  test('updateServingCount scales grams and keeps the Serving', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final piring = await app.nutrition.addServing(rice, '1 piring', 200, weighed: false);
    final id = await app.foodLog.logServing(rice, piring, count: 1, at: lunchTime, slot: slot['Lunch']!);
    await app.foodLog.updateServingCount(id, count: 1.5, at: lunchTime, slot: slot['Dinner']!);
    final e = (await app.foodLog.entries(today)).single;
    expect((e.grams, e.serving?.count, e.serving?.name, e.slotId), (300.0, 1.5, '1 piring', slot['Dinner']));
  });

  test('updateServingCount rejects a count of 0 and an entry logged in grams', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final piring = await app.nutrition.addServing(rice, '1 piring', 200, weighed: false);
    final id = await app.foodLog.logServing(rice, piring, count: 1, at: lunchTime, slot: slot['Lunch']!);
    expect(() => app.foodLog.updateServingCount(id, count: 0, at: lunchTime, slot: slot['Lunch']!), throwsArgumentError);
    final grams = await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: slot['Lunch']!);
    expect(() => app.foodLog.updateServingCount(grams, count: 2, at: lunchTime, slot: slot['Lunch']!), throwsStateError);
    expect((await app.foodLog.entries(today)).map((e) => e.grams), unorderedEquals([200.0, 100.0]));
  });
}
