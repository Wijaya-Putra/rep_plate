import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:rep_plate/screens/meal_prompt_screen.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

Map<String, Object?> item({String name = 'Nasi goreng', num grams = 250, Map<String, Object?>? per100g}) => {
      'name': name,
      'grams': grams,
      'per_100g': per100g ??
          {
            'energy_kcal': 168, 'protein_g': 4.5, 'carbohydrate_g': 25, 'sugar_g': null,
            'fiber_g': 1, 'fat_g': 5, 'saturated_fat_g': 1.2, 'sodium_mg': 420,
          },
    };

String reply(List<Map<String, Object?>> items, {String schema = 'repplate.meal.v1', Map<String, Object?>? extra}) =>
    jsonEncode({'schema': schema, 'items': items, ...?extra});

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  test('the prompt names the schema and asks for Indonesian food names', () {
    expect(app.mealPrompt.text, contains('repplate.meal.v1'));
    expect(app.mealPrompt.text, contains('Indonesian'));
  });

  test('a valid reply parses; null nutrients are N/A', () {
    final r = app.mealPrompt.parse(reply([item()]));
    expect(r.errors, isEmpty);
    final i = r.items.single;
    expect(i.name, 'Nasi goreng');
    expect(i.grams, 250);
    expect(i.per100g[Nutrient.energyKcal], 168);
    expect(i.per100g.containsKey(Nutrient.sugarG), isFalse);
  });

  test('a reply with other schema, unknown keys, bad values or bad JSON is rejected with field errors', () {
    expect(app.mealPrompt.parse('not json').errors, isNotEmpty);
    expect(app.mealPrompt.parse(reply([item()], schema: 'repplate.label.v1')).errors.single, contains('schema'));
    expect(app.mealPrompt.parse(reply([item()], extra: {'foo': 1})).errors.single, contains('foo'));
    expect(app.mealPrompt.parse(reply([])).errors.single, contains('items'));
    final bad = app.mealPrompt.parse(reply([
      item(grams: -5),
      item(per100g: {'energy_kcal': 1, 'bogus': 2}),
    ]));
    expect(bad.items, isEmpty);
    expect(bad.errors.join('\n'), allOf(contains('items[0].grams'), contains('items[1].per_100g.bogus'),
        contains('items[1].per_100g.protein_g')));
  });

  test('saved items become Low accuracy Food Log Entries', () async {
    final r = app.mealPrompt.parse(reply([item(), item(name: 'Es teh', grams: 200)]));
    final slot = (await app.foodLog.mealSlots()).first.id;
    final at = DateTime(2026, 12, 10, 12);
    await app.mealPrompt.save(r.items, at: at, slot: slot);

    final entries = await app.foodLog.entries(DateTime(2026, 12, 10));
    expect(entries.map((e) => e.foodName), ['Nasi goreng', 'Es teh']);
    expect(entries.every((e) => e.accuracy.level == AccuracyLevel.low), isTrue);
    expect(entries.first.amount(Nutrient.energyKcal), 420);
  });

  testWidgets('screen saves into the chosen Meal Slot and day', (t) async {
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final slots = await app.foodLog.mealSlots();
    final dinner = slots.last.id;
    final day = DateTime(2026, 12, 5);
    await t.pumpWidget(ShadApp(
        home: MealPromptScreen(app: app, day: day, slot: dinner, now: DateTime(2026, 12, 10, 8))));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText).first, reply([item()]));
    await t.tap(find.text('Check reply'));
    await t.pumpAndSettle();
    expect(find.text('Low accuracy'), findsOneWidget);
    await t.tap(find.text('Save entry'));
    await t.pumpAndSettle();
    final e = (await app.foodLog.entries(day)).single;
    expect(e.slotId, dinner);
  });
}
