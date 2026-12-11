import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  test('search finds a TKPI Food by Indonesian name, offline', () async {
    final hits = await app.nutrition.searchTkpi('TEMPE');
    expect(hits.single.name, startsWith('Tempe'));
    expect(hits.single.per100g[Nutrient.proteinG], isNotNull);
    expect(await app.nutrition.searchTkpi('zzz'), isEmpty);
  });

  test('TKPI has no sugar or saturated fat: they stay N/A in the log', () async {
    final food = await app.nutrition.tkpiFood((await app.nutrition.searchTkpi('nasi putih')).first);
    final slot = (await app.foodLog.mealSlots()).first.id;
    await app.foodLog.log(food, grams: 200, at: DateTime(2026, 12, 10, 12), slot: slot);
    final entry = (await app.foodLog.entries(DateTime(2026, 12, 10))).single;
    expect(entry.amount(Nutrient.energyKcal), 360);
    expect(entry.amount(Nutrient.sugarG), isNull);
    expect(entry.amount(Nutrient.saturatedFatG), isNull);
  });

  test('a weighed TKPI entry is High accuracy, a guessed Serving is Medium', () async {
    final food = await app.nutrition.tkpiFood((await app.nutrition.searchTkpi('nasi putih')).first);
    expect((await app.nutrition.tkpiFood((await app.nutrition.searchTkpi('nasi putih')).first)).id, food.id);
    final slot = (await app.foodLog.mealSlots()).first.id;
    final at = DateTime(2026, 12, 10, 12);
    await app.foodLog.log(food, grams: 100, at: at, slot: slot);
    final guess = await app.nutrition.addServing(food, ' 1 centong', 100, weighed: false);
    await app.foodLog.logServing(food, guess, count: 1, at: at, slot: slot);
    final levels = [for (final e in await app.foodLog.entries(DateTime(2026, 12, 10))) e.accuracy.level];
    expect(levels, unorderedEquals([AccuracyLevel.high, AccuracyLevel.medium]));
  });
}
