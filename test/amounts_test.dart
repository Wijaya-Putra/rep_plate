import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/quick_add_screen.dart';
import 'package:rep_plate/screens/serving_form_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

final day = DateTime(2026, 12, 10);
final noon = DateTime(2026, 12, 10, 12, 30);

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await settle(t);
}

void main() {
  late AppLayer app;
  late Food tempe;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));

  Future<void> addTempe() async =>
      tempe = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 200});

  Future<List<FoodLogEntry>> entries() => app.foodLog.entries(day);

  group('app layer', () {
    tearDown(() => app.close());

    test('an edited Serving keeps past entries as logged', () async {
      await addTempe();
      final s = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: true);
      await app.foodLog.logServing(tempe, s, count: 2, at: noon, slot: 1);

      await app.nutrition.updateServing(s.id, '1 papan', 80, weighed: false);

      final edited = (await app.nutrition.servings(tempe)).single;
      expect((edited.name, edited.grams, edited.weighed), ('1 papan', 80, false));
      expect((await entries()).single.amountText, '2 × 1 potong (50 g)');
    });

    test('an entry logged in grams changes to a guessed Serving', () async {
      await addTempe();
      final id = await app.foodLog.log(tempe, grams: 100, at: noon, slot: 1);
      final s = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: false);

      await app.foodLog.updateServingCount(id, count: 3, at: noon, slot: 2, serving: s);

      final e = (await entries()).single;
      expect((e.amountText, e.slotId, e.accuracy.level), ('3 × 1 potong (75 g)', 2, AccuracyLevel.medium));
    });

    test('a listener can read the database after a Serving is logged', () async {
      await addTempe();
      final s = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: true);
      Future<List<FoodLogEntry>>? reload;
      app.addListener(() => reload = entries());

      await app.foodLog.logServing(tempe, s, count: 1, at: noon, slot: 1);

      expect(await reload, hasLength(1));
    });

    test('deleting a Food keeps the values of past entries and removes it from Saved Meals', () async {
      await addTempe();
      final s = await app.nutrition.addServing(tempe, '1 potong', 25, weighed: true);
      await app.foodLog.logServing(tempe, s, count: 2, at: noon, slot: 1);
      await app.savedMeals.create('Lunch box', [(tempe.id, 50)]);

      await app.foodLog.deleteFood(tempe.id);

      expect(await app.nutrition.foods(), isEmpty);
      expect(await app.nutrition.servings(tempe), isEmpty);
      expect((await app.savedMeals.all()).single.items, isEmpty);
      final e = (await entries()).single;
      expect((e.foodName, e.foodId, e.amount(Nutrient.energyKcal)), ('Tempe', null, 100));
    });
  });

  group('screens', () {
    Future<void> open(WidgetTester t, Widget Function() screen) async {
      t.view.physicalSize = const Size(390, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      addTearDown(() => t.runAsync(app.close));
      // Over another page, so the screen can close.
      await t.pumpWidget(ShadApp(
        home: Builder(
          builder: (context) => Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => screen())),
              child: const Text('Diary'),
            ),
          ),
        ),
      ));
      await tap(t, find.text('Diary'));
    }

    testWidgets('portion chips are as wide as their text and share a line', (t) async {
      await t.runAsync(addTempe);
      await open(t, () => EntryScreen(app: app, foodName: 'Tempe', food: tempe, day: day, slot: 1, now: noon));
      final chips = [for (final g in ['50 g', '100 g', '150 g']) t.getRect(find.text(g))];
      expect(chips.map((r) => r.center.dy).toSet(), hasLength(1));
      expect(chips[1].left - chips[0].right, 14 + 8 + 14);
      expect(t.getSize(find.ancestor(of: find.text('50 g'), matching: find.byType(GestureDetector)).first).height, 40);
    });

    testWidgets('Log food: pick a Serving from the list and set how many', (t) async {
      await t.runAsync(() async {
        await addTempe();
        await app.nutrition.addServing(tempe, '1 potong', 85, weighed: true);
      });
      await open(t, () => EntryScreen(app: app, foodName: 'Tempe', food: tempe, day: day, slot: 1, now: noon));
      await tap(t, find.text('Servings'));
      expect(find.text('85 g · 170 kcal'), findsOneWidget);
      expect(find.text('100 g'), findsOneWidget);
      await tap(t, find.bySemanticsLabel('Half a serving more'));
      await tap(t, find.bySemanticsLabel('Half a serving more'));
      expect(find.text('2 potong · 170 g'), findsOneWidget);
      await tap(t, find.text('Add to Lunch'));
      final e = (await t.runAsync(entries))!.single;
      expect((e.amountText, e.accuracy.level), ('2 × 1 potong (170 g)', AccuracyLevel.high));
    });

    testWidgets('Log food: the 100 g choice logs grams', (t) async {
      await t.runAsync(() async {
        await addTempe();
        await app.nutrition.addServing(tempe, '1 potong', 85, weighed: true);
      });
      await open(t, () => EntryScreen(app: app, foodName: 'Tempe', food: tempe, day: day, slot: 1, now: noon));
      await tap(t, find.text('Servings'));
      await tap(t, find.text('100 g'));
      await tap(t, find.text('Add to Lunch'));
      final e = (await t.runAsync(entries))!.single;
      expect((e.grams, e.serving), (100, null));
    });

    testWidgets('Edit entry: change a grams entry to a Serving', (t) async {
      late FoodLogEntry entry;
      await t.runAsync(() async {
        await addTempe();
        await app.nutrition.addServing(tempe, '1 potong', 85, weighed: false);
        await app.foodLog.log(tempe, grams: 150, at: noon, slot: 1);
        entry = (await entries()).single;
      });
      await open(t, () => EntryScreen(app: app, foodName: 'Tempe', entry: entry, now: noon));
      await tap(t, find.text('Servings'));
      await tap(t, find.text('Save changes'));
      expect((await t.runAsync(entries))!.single.amountText, '1 × 1 potong (85 g)');
    });

    testWidgets('a message about a limit shows 10,000 with a separator', (t) async {
      late FoodLogEntry entry;
      await t.runAsync(() async {
        await addTempe();
        await app.foodLog.log(tempe, grams: 150, at: noon, slot: 1);
        entry = (await entries()).single;
      });
      Future<void> check(Widget screen, String field, String save, String message) async {
        t.view.physicalSize = const Size(390, 2400);
        t.view.devicePixelRatio = 1;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(ShadApp(home: screen));
        await settle(t);
        final input = find.descendant(
            of: find.ancestor(of: find.text(field), matching: find.byType(ShadInputFormField)).first,
            matching: find.byType(EditableText));
        await t.enterText(input, '20000');
        await tap(t, find.text(save));
        expect(find.text(message), findsOneWidget, reason: '$screen');
      }

      addTearDown(t.view.reset);
      addTearDown(() => t.runAsync(app.close));
      const grams = 'Enter grams from 0 to 10,000';
      await check(EntryScreen(app: app, foodName: 'Tempe', entry: entry, now: noon), 'Amount', 'Save changes', grams);
      await check(FoodFormScreen(app: app, food: tempe), 'Usual portion', 'Save changes', '$grams, or leave empty');
      await check(QuickAddScreen(app: app, slot: 1), 'Protein', 'Add to Lunch', 'Enter 0 to 10,000');
      await check(ServingFormScreen(app: app, food: tempe), 'Weight', 'Save serving', grams);
    });

    testWidgets('Edit food: lists Servings, edits one, and deletes the Food', (t) async {
      await t.runAsync(() async {
        await addTempe();
        await app.nutrition.addServing(tempe, '1 potong', 85, weighed: true);
        await app.foodLog.log(tempe, grams: 150, at: noon, slot: 1);
      });
      await open(t, () => FoodFormScreen(app: app, food: tempe));
      expect(find.text('Edit food'), findsOneWidget);
      expect(find.text('Serving sizes'), findsOneWidget);
      expect(find.text('85 g · 170 kcal'), findsOneWidget);

      await tap(t, find.text('1 potong'));
      await t.enterText(find.byType(EditableText).at(1), '90');
      await tap(t, find.text('I guessed it'));
      await tap(t, find.text('Save serving'));
      expect(find.text('90 g · 180 kcal'), findsOneWidget);
      expect((await t.runAsync(() => app.nutrition.servings(tempe)))!.single.weighed, false);

      await tap(t, find.text('Delete food'));
      await tap(t, find.text('Delete'));
      expect(find.text('Edit food'), findsNothing);
      expect(await t.runAsync(app.nutrition.foods), isEmpty);
      expect((await t.runAsync(entries))!.single.amount(Nutrient.energyKcal), 300);
    });
  });
}
