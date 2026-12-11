import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

final lunchTime = DateTime(2026, 12, 10, 12, 30);
final today = DateTime(2026, 12, 10);

Future<List<String>> names(AppLayer app) async => [for (final s in await app.foodLog.mealSlots()) s.name];

Future<int> idOf(AppLayer app, String name) async =>
    (await app.foodLog.mealSlots()).firstWhere((s) => s.name == name).id;

void main() {
  group('in memory', inMemory);
  group('on a database file', onFile);
}

void inMemory() {
  late AppLayer app;
  late Food rice;
  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
  });
  tearDown(() => app.close());

  test('the default Meal Slots are Breakfast, Lunch, Dinner, Snack', () async {
    expect(await names(app), ['Breakfast', 'Lunch', 'Dinner', 'Snack']);
  });

  test('the user can rename, add and reorder Meal Slots', () async {
    await app.foodLog.renameMealSlot(await idOf(app, 'Snack'), 'Camilan');
    final supper = await app.foodLog.addMealSlot('Sahur');
    expect(await names(app), ['Breakfast', 'Lunch', 'Dinner', 'Camilan', 'Sahur']);

    final ids = [for (final s in await app.foodLog.mealSlots()) s.id];
    await app.foodLog.reorderMealSlots([supper, ...ids.where((id) => id != supper)]);
    expect(await names(app), ['Sahur', 'Breakfast', 'Lunch', 'Dinner', 'Camilan']);
  });

  test('removing a Meal Slot with entries moves them to the chosen slot; no entry is lost', () async {
    final snack = await idOf(app, 'Snack');
    final dinner = await idOf(app, 'Dinner');
    await app.foodLog.log(rice, grams: 100, at: lunchTime, slot: snack);
    await app.foodLog.log(rice, grams: 50, at: lunchTime, slot: snack);
    expect(await app.foodLog.hasEntries(snack), isTrue);
    expect(() => app.foodLog.removeMealSlot(snack), throwsArgumentError);
    expect(() => app.foodLog.removeMealSlot(snack, moveTo: snack), throwsArgumentError);
    expect(await names(app), contains('Snack'));

    await app.foodLog.removeMealSlot(snack, moveTo: dinner);
    expect(await names(app), ['Breakfast', 'Lunch', 'Dinner']);
    expect([for (final e in await app.foodLog.entries(today)) e.slotId], [dinner, dinner]);
  });

  test('a Meal Slot without entries is removed without asking', () async {
    final lunch = await idOf(app, 'Lunch');
    expect(await app.foodLog.hasEntries(lunch), isFalse);
    await app.foodLog.removeMealSlot(lunch);
    expect(await names(app), ['Breakfast', 'Dinner', 'Snack']);
  });
}

void onFile() {
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('rep_plate_test');
    file = File('${dir.path}/db.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('Meal Slot names, order and removals survive a restart', () async {
    var app = AppLayer(AppDatabase(NativeDatabase(file)));
    await app.foodLog.removeMealSlot(await idOf(app, 'Lunch'));
    await app.foodLog.renameMealSlot(await idOf(app, 'Breakfast'), 'Sarapan');
    final ids = [for (final s in await app.foodLog.mealSlots()) s.id];
    await app.foodLog.reorderMealSlots(ids.reversed.toList());
    await app.close();

    app = AppLayer(AppDatabase(NativeDatabase(file)));
    expect(await names(app), ['Snack', 'Dinner', 'Sarapan']);
    await app.close();
  });

  test('upgrading a schema v3 database keeps the Meal Slot of each entry', () async {
    // Build the current schema, then turn it back into v3: no meal_slots table, and the
    // slot column holds the old enum index (0 Breakfast, 1 Lunch, 2 Dinner, 3 Snack).
    final db = AppDatabase(NativeDatabase(file));
    // Also drop the other v4 tables so the upgrade must create all of them together.
    for (final t in ['meal_slots', 'entry_servings', 'servings', 'target_overrides']) {
      await db.customStatement('DROP TABLE $t');
    }
    for (final (slot, hour) in [(2, 19), (0, 7), (3, 16), (1, 12)]) {
      await db.customStatement(
        'INSERT INTO food_log_entries (food_name, source, grams, eaten_at, slot, energy_kcal) '
        "VALUES ('Nasi', 0, 100, ${DateTime(2026, 12, 10, hour).millisecondsSinceEpoch ~/ 1000}, $slot, 180)",
      );
    }
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    final app = AppLayer(AppDatabase(NativeDatabase(file)));
    final slots = {for (final s in await app.foodLog.mealSlots()) s.id: s.name};
    expect(
      [for (final e in await app.foodLog.entries(today)) slots[e.slotId]],
      ['Breakfast', 'Lunch', 'Snack', 'Dinner'],
    );
    // The upgrade also created the Serving and target tables.
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    await app.foodLog.logServing(rice, await app.nutrition.addServing(rice, '1 piring', 200, weighed: false),
        count: 1, at: DateTime(2026, 12, 10, 13), slot: 1);
    await app.targets.override(Target.proteinG, 150);
    await app.close();
  });
}
