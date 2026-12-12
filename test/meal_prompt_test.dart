import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:rep_plate/screens/meal_prompt_screen.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/ui.dart';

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

  test('a save that fails leaves no new Food behind', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final broken = AppLayer(db);
    addTearDown(broken.close);
    await db.customStatement("CREATE TRIGGER fail BEFORE INSERT ON food_log_entries "
        "WHEN new.food_name = 'Es teh' BEGIN SELECT RAISE(ABORT, 'x'); END");
    final r = broken.mealPrompt.parse(reply([item(), item(name: 'Es teh')]));

    await expectLater(broken.mealPrompt.save(r.items, at: DateTime(2026, 12, 10), slot: 0), throwsA(anything));

    expect(await broken.nutrition.foods(), isEmpty);
    expect(await broken.foodLog.entries(DateTime(2026, 12, 10)), isEmpty);
  });

  Future<void> open(WidgetTester t, Widget home) async {
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(home: home));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> check(WidgetTester t, String text) async {
    await t.enterText(find.byType(EditableText).first, text);
    await tap(t, find.text('Check reply'));
  }

  testWidgets('a valid reply opens the check screen; it saves into the chosen Meal Slot and day', (t) async {
    final slots = await app.foodLog.mealSlots();
    final day = DateTime(2026, 12, 5);
    await open(t, MealPromptScreen(app: app, day: day, slot: slots[1].id, now: DateTime(2026, 12, 10, 8)));
    expect(find.text('Meal photo'), findsOneWidget);
    await check(t, reply([item(), item(name: 'Sate ayam', grams: 120)]));

    expect(find.text('Check meal photo'), findsOneWidget);
    expect(find.text('Found 2 foods'), findsOneWidget);
    expect(find.text('420 kcal'), findsOneWidget);
    expect(find.textContaining('low-accuracy entries'), findsOneWidget);
    await tap(t, find.text('Lunch'));
    await tap(t, find.text('Dinner'));
    await tap(t, find.text('Save 2 entries to Dinner'));

    final entries = await app.foodLog.entries(day);
    expect(entries.map((e) => e.foodName), ['Nasi goreng', 'Sate ayam']);
    expect(entries.every((e) => e.slotId == slots[2].id && e.accuracy.level == AccuracyLevel.low), isTrue);
  });

  testWidgets('the user changes grams, removes a Food and adds a missed one', (t) async {
    await app.nutrition.addFood('Kerupuk', FoodSource.estimate, {Nutrient.energyKcal: 500});
    final now = DateTime(2026, 12, 10, 12);
    await open(t, MealPromptScreen(app: app, now: now));
    await check(t, reply([item(), item(name: 'Es teh', grams: 200)]));

    await t.enterText(find.byType(EditableText).first, '100');
    await t.pumpAndSettle();
    await tap(t, find.byIcon(LucideIcons.x).last);
    expect(find.text('Es teh'), findsNothing);
    await tap(t, find.text('+ Add a food it missed'));
    await tap(t, find.text('Kerupuk'));
    expect(find.text('Found 2 foods'), findsOneWidget);
    expect(find.text('668 kcal'), findsOneWidget); // 168 + 500, the total

    await t.enterText(find.byType(EditableText).last, '0');
    await t.pumpAndSettle();
    await tap(t, find.text('Save 2 entries to Lunch'));
    expect(await app.foodLog.entries(now), isEmpty);
    await t.pump(const Duration(seconds: 6)); // the toast
    await t.pumpAndSettle();

    await t.enterText(find.byType(EditableText).last, '20');
    await t.pumpAndSettle();
    await tap(t, find.text('Save 2 entries to Lunch'));
    final entries = await app.foodLog.entries(now);
    expect(entries.map((e) => (e.foodName, e.grams)), [('Nasi goreng', 100.0), ('Kerupuk', 20.0)]);
    expect(entries.every((e) => e.accuracy.level == AccuracyLevel.low), isTrue);
    expect((await app.nutrition.foods()).where((f) => f.name == 'Kerupuk'), hasLength(1));
  });

  testWidgets('a missed Food that does not exist yet is typed in the manual Food form', (t) async {
    final now = DateTime(2026, 12, 10, 12);
    await open(t, MealPromptScreen(app: app, now: now));
    await check(t, reply([item()]));

    await tap(t, find.text('+ Add a food it missed'));
    await t.enterText(find.byType(EditableText).at(0), 'Sambal');
    await t.enterText(find.byType(EditableText).at(1), '80');
    await tap(t, find.text('Save food'));
    expect(find.text('Found 2 foods'), findsOneWidget);
    await tap(t, find.text('Save 2 entries to Lunch'));

    final entries = await app.foodLog.entries(now);
    expect(entries.map((e) => (e.foodName, e.grams)), [('Nasi goreng', 250.0), ('Sambal', 100.0)]);
    expect((await app.nutrition.foods()).where((f) => f.name == 'Sambal'), hasLength(1));
  });

  testWidgets('an unreadable reply shows a message and Copy prompt again; nothing is saved', (t) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') copied = (c.arguments as Map)['text'] as String;
      return null;
    });
    await open(t, MealPromptScreen(app: app));
    await check(t, 'Sure! That looks like a tasty plate of sate.');

    expect(find.textContaining('No foods found in this reply.'), findsOneWidget);
    expect(find.text('Check meal photo'), findsNothing);
    await tap(t, find.text('Copy prompt again'));
    expect(copied, app.mealPrompt.text);
    expect(await app.nutrition.foods(), isEmpty);
    await t.pump(const Duration(seconds: 6)); // the toast

    await check(t, reply([item()]));
    expect(find.text('Check meal photo'), findsOneWidget);
  });

  testWidgets('saving from Add food closes it and goes back to where it was opened', (t) async {
    final now = DateTime(2026, 12, 10, 12);
    await open(t, Builder(builder: (c) => ShadButton(
        onPressed: () => pushScreen<void>(c, FoodPickerScreen(app: app, now: now)), child: const Text('open'))));
    await tap(t, find.text('open'));
    await tap(t, find.text('Meal photo'));
    await check(t, reply([item()]));
    await tap(t, find.text('Save 1 entry to Lunch'));
    expect(find.text('open'), findsOneWidget);
    expect(await app.foodLog.entries(now), hasLength(1));
  });
}
