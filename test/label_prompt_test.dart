import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Map<String, dynamic> reply({Map<String, dynamic>? perServing, Map<String, dynamic>? extra}) => {
        'schema': 'repplate.label.v1',
        'name': 'Biskuit',
        'serving_size_g': 25,
        'per_serving': {
          'energy_kcal': 120,
          'protein_g': 2,
          'carbohydrate_g': 18,
          'sugar_g': null,
          'fiber_g': 1,
          'fat_g': 5,
          'saturated_fat_g': 2,
          'sodium_mg': 100,
          ...?perServing,
        },
        ...?extra,
      };

  test('the prompt names the schema and every nutrient key', () {
    expect(labelPrompt, contains('repplate.label.v1'));
    expect(labelPrompt, contains('"sodium_mg"'));
    expect(labelPrompt, contains('"vitamin_c_mg"'));
  });

  test('a valid reply converts per serving to per 100 g, and null becomes N/A', () {
    final food = parseLabelReply(jsonEncode(reply())).food!;
    expect(food.name, 'Biskuit');
    expect(food.per100g[Nutrient.energyKcal], 480);
    expect(food.per100g[Nutrient.sodiumMg], 400);
    expect(food.per100g.containsKey(Nutrient.sugarG), isFalse);
  });

  test('a reply inside a code fence is accepted', () {
    expect(parseLabelReply('```json\n${jsonEncode(reply())}\n```').food, isNotNull);
  });

  test('an invalid reply lists each bad field', () {
    final bad = reply(perServing: {'protein_g': -1, 'fat_g': 'lots', 'bogus': 1}, extra: {'schema': 'v2', 'x': 1});
    (bad['per_serving'] as Map).remove('sodium_mg');
    final r = parseLabelReply(jsonEncode(bad));
    expect(r.food, isNull);
    expect(r.errors.join('\n'), allOf(
      contains('schema:'), contains('x: unknown'), contains('per_serving.protein_g'),
      contains('per_serving.fat_g'), contains('per_serving.bogus: unknown'), contains('per_serving.sodium_mg: missing'),
    ));
    expect(parseLabelReply('hello').errors, ['reply: not valid JSON']);
  });

  test('an invalid reply saves nothing', () async {
    parseLabelReply('{}');
    expect(await app.nutrition.foods(), isEmpty);
  });

  test('a label Food logged by weight is High accuracy', () async {
    final parsed = parseLabelReply(jsonEncode(reply())).food!;
    final food = await app.nutrition.addFood(parsed.name, FoodSource.label, parsed.per100g);
    await app.foodLog.log(food, grams: 50, at: DateTime(2026, 12, 10, 8), slot: 0);
    final entry = (await app.foodLog.entries(DateTime(2026, 12, 10))).single;
    expect(entry.accuracy.level, AccuracyLevel.high);
  });
}
