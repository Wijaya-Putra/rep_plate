import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 12, 10, 12);
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<Food> food(String name, double? sugar, {FoodSource source = FoodSource.label}) =>
      app.nutrition.addFood(name, source, {Nutrient.energyKcal: 100, Nutrient.sugarG: ?sugar});

  test('the day sums the sugar of every entry and is complete when every Food has a value', () async {
    await app.foodLog.log(await food('Teh manis', 9.6), grams: 250, at: day, slot: 0);
    await app.foodLog.log(await food('Telur', 0), grams: 60, at: day, slot: 1);
    await app.foodLog.log(await food('Pisang', 16), grams: 100, at: DateTime(2026, 12, 11, 8), slot: 0);

    final sugar = await app.foodLog.sugarOn(day);

    expect(sugar.grams, 24);
    expect(sugar.incomplete, isFalse);
    expect(sugar.foods, isEmpty);
  });

  test('a Food with no sugar value counts as 0 g and is listed once', () async {
    final uduk = await food('Nasi uduk', null, source: FoodSource.tkpi);
    await app.foodLog.log(await food('Teh manis', 10), grams: 100, at: day, slot: 0);
    await app.foodLog.log(uduk, grams: 100, at: day, slot: 0);
    await app.foodLog.log(uduk, grams: 50, at: day, slot: 1);
    final tempe = await food('Tempe goreng', null, source: FoodSource.tkpi);
    await app.foodLog.log(tempe, grams: 100, at: day, slot: 1);
    await app.foodLog.deleteFood(tempe.id); // a deleted Food stays in the list, by its logged name

    final sugar = await app.foodLog.sugarOn(day);

    expect(sugar.grams, 10);
    expect(sugar.incomplete, isTrue);
    expect([for (final e in sugar.foods) (e.foodName, e.foodId, e.slotId, e.source)], [
      ('Nasi uduk', uduk.id, 0, FoodSource.tkpi),
      ('Tempe goreng', null, 1, FoodSource.tkpi),
    ]);
  });

  test('a Quick Add with no sugar makes the day incomplete but is not a Food in the list', () async {
    await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 800}, at: day, slot: 1);
    await app.foodLog.quickAdd('Es teh', {Nutrient.energyKcal: 80, Nutrient.sugarG: 20}, at: day, slot: 1);

    final sugar = await app.foodLog.sugarOn(day);

    expect((sugar.grams, sugar.incomplete, sugar.quickAdds), (20, true, 1));
    expect(sugar.foods, isEmpty);
  });

  test('"Add sugar" to a TKPI Food fills its entries of every day that have none and takes it off the list', () async {
    final uduk = await food('Nasi uduk', null, source: FoodSource.tkpi);
    await app.foodLog.log(uduk, grams: 200, at: day, slot: 0);
    await app.foodLog.log(uduk, grams: 50, at: day, slot: 1);
    await app.foodLog.log(await food('Tempe', null, source: FoodSource.tkpi), grams: 100, at: day, slot: 1);
    final before = DateTime(2026, 12, 9, 12);
    await app.foodLog.log(uduk, grams: 100, at: before, slot: 0);

    await app.foodLog.editFood(uduk.id, 'Nasi uduk santan', FoodSource.tkpi,
        {Nutrient.energyKcal: 300, Nutrient.sugarG: 4}, applyToPastEntries: false, fillMissingSugar: true);

    final sugar = await app.foodLog.sugarOn(day);
    expect(sugar.grams, 10); // 4 g per 100 g, 250 g eaten
    expect([for (final e in sugar.foods) e.foodName], ['Tempe']);
    // The rest of each entry stays as logged; past days get the sugar too.
    final e = (await app.foodLog.entries(day)).first;
    expect((e.foodName, e.source, e.amount(Nutrient.energyKcal)), ('Nasi uduk', FoodSource.tkpi, 200));
    expect((await app.foodLog.sugarOn(before)).grams, 4);
    expect((await app.nutrition.foods()).firstWhere((f) => f.id == uduk.id).per100g[Nutrient.sugarG], 4);
  });

  test('"Add sugar" keeps a sugar value that was logged before, and a blank one changes nothing', () async {
    final tea = await food('Teh', 10);
    await app.foodLog.log(tea, grams: 100, at: day, slot: 0);
    await app.foodLog.editFood(tea.id, 'Teh', FoodSource.label, {Nutrient.energyKcal: 100}, applyToPastEntries: false);
    await app.foodLog.log((await app.nutrition.foods()).single, grams: 100, at: day, slot: 1);

    await app.foodLog.editFood(tea.id, 'Teh', FoodSource.label, {Nutrient.energyKcal: 100},
        applyToPastEntries: false, fillMissingSugar: true);
    expect((await app.foodLog.sugarOn(day)).foods, hasLength(1));

    await app.foodLog.editFood(tea.id, 'Teh', FoodSource.label, {Nutrient.energyKcal: 100, Nutrient.sugarG: 0},
        applyToPastEntries: false, fillMissingSugar: true);
    final sugar = await app.foodLog.sugarOn(day);
    expect((sugar.grams, sugar.incomplete), (10, false));
  });

  test('a deleted Food gets its sugar on its logged entries of every day', () async {
    final tempe = await food('Tempe goreng', null);
    await app.foodLog.log(tempe, grams: 100, at: day, slot: 0);
    await app.foodLog.log(tempe, grams: 50, at: day, slot: 1);
    await app.foodLog.log(await food('Tahu', null), grams: 100, at: day, slot: 1);
    await app.foodLog.log(tempe, grams: 100, at: DateTime(2026, 12, 11, 8), slot: 1);
    await app.foodLog.deleteFood(tempe.id);
    // A new Food with the same name is a different Food.
    await app.foodLog.log(await food('Tempe goreng', null), grams: 100, at: day, slot: 2);

    await app.foodLog.addSugarToEntries((await app.foodLog.sugarOn(day)).foods.first, 2);

    final sugar = await app.foodLog.sugarOn(day);
    expect(sugar.grams, 3);
    expect([for (final e in sugar.foods) (e.foodName, e.slotId)], [('Tahu', 1), ('Tempe goreng', 2)]);
    expect((await app.foodLog.sugarOn(DateTime(2026, 12, 11))).incomplete, isFalse);
  });

  test('a Quick Add with no sugar is listed until it gets a value', () async {
    await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 700}, at: day, slot: 2);
    final e = (await app.foodLog.sugarOn(day)).quickAddEntries.single;
    expect((e.foodName, e.slotId), ('Buffet', 2));

    await app.foodLog.updateQuickAdd(e.id, 'Buffet', {Nutrient.energyKcal: 700, Nutrient.sugarG: 18}, at: day, slot: 2);

    final sugar = await app.foodLog.sugarOn(day);
    expect((sugar.grams, sugar.incomplete, sugar.quickAdds), (18, false, 0));
  });

  test('the limit is passed only when the shown grams are above it', () async {
    final syrup = await food('Sirup', 50);
    await app.foodLog.log(syrup, grams: 100, at: day, slot: 0);
    expect((await app.foodLog.sugarOn(day)).isOver(50), isFalse);
    await app.foodLog.log(syrup, grams: 0.4, at: day, slot: 0); // 50.2 g, shown as 50 g
    expect((await app.foodLog.sugarOn(day)).isOver(50), isFalse);
    await app.foodLog.log(syrup, grams: 2, at: day, slot: 0);
    expect((await app.foodLog.sugarOn(day)).isOver(50), isTrue);
  });

  test('the Sugar Target is 50 g until it is changed, and a backup keeps it', () async {
    expect((await app.settings.read()).sugarTargetG, 50);
    await app.settings.save(sugarTargetG: 30);
    await app.settings.save(keepScreenOn: false); // other options leave it alone
    expect((await app.settings.read()).sugarTargetG, 30);

    final phone = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(phone.close);
    await phone.backup.import(await app.backup.export());
    expect((await phone.settings.read()).sugarTargetG, 30);
    await phone.dataDeletion.deleteAll();
    expect((await phone.settings.read()).sugarTargetG, 30); // a target, like the Calorie Target, is never deleted
  });
}
