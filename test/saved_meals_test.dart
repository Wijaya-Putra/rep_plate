import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/saved_meals_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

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

  Future<int> breakfast() async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    return app.savedMeals.create('Breakfast', [(rice.id, 100), (egg.id, 50)]);
  }

  test('an unticked Food is not logged', () async {
    await app.savedMeals.log(await breakfast(), at: noon, slot: 2, skip: {0});

    final e = (await app.foodLog.entries(day)).single;
    expect((e.foodName, e.grams, e.slotId), ('Telur', 50.0, 2));
  });

  test('a listener can read the database after a Saved Meal is logged', () async {
    final id = await breakfast();
    Future<List<FoodLogEntry>>? reload;
    app.addListener(() => reload = app.foodLog.entries(day));

    await app.savedMeals.log(id, at: noon, slot: 0);

    expect(await reload, hasLength(2));
  });

  test('rename keeps the Foods', () async {
    await app.savedMeals.rename(await breakfast(), 'Sarapan');

    final meal = (await app.savedMeals.all()).single;
    expect((meal.name, meal.items.length), ('Sarapan', 2));
  });

  test('the Foods logged on a day add up per Food; a deleted Food is left out', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    await app.foodLog.log(rice, grams: 100, at: noon, slot: 0);
    await app.foodLog.log(egg, grams: 50, at: noon, slot: 0);
    await app.foodLog.log(rice, grams: 60, at: noon, slot: 1);
    await app.foodLog.log(rice, grams: 500, at: DateTime(2026, 12, 9, 12), slot: 1);
    await app.foodLog.deleteFood(egg.id);

    final items = await app.savedMeals.itemsLoggedOn(day);

    expect([for (final i in items) (i.food.name, i.grams)], [('Nasi', 160.0)]);
  });

  test('a Meal Slot gives its own Foods only; a Quick Add is left out', () async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final egg = await app.nutrition.addFood('Telur', FoodSource.label, {Nutrient.energyKcal: 150});
    await app.foodLog.log(rice, grams: 100, at: noon, slot: 1);
    await app.foodLog.log(rice, grams: 60, at: noon, slot: 1);
    await app.foodLog.log(egg, grams: 50, at: noon, slot: 0);
    await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: noon, slot: 1);

    final items = await app.savedMeals.itemsLoggedOn(day, slot: 1);

    expect([for (final i in items) (i.food.name, i.grams)], [('Nasi', 160.0)]);
    expect(await app.savedMeals.itemsLoggedOn(day, slot: 2), isEmpty);
  });

  group('screens', () {
    Finder button(String tooltip) => find.byWidgetPredicate((w) => w is AppIconButton && w.tooltip == tooltip);

    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.tap(f);
      await settle(t);
    }

    Future<void> open(WidgetTester t) async {
      t.view.physicalSize = const Size(390, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      addTearDown(() => t.runAsync(app.close));
      await t.runAsync(breakfast);
      await t.pumpWidget(ShadApp(theme: appTheme(), builder: appBuilder, home: SavedMealsScreen(app: app)));
      await settle(t);
    }

    Future<List<FoodLogEntry>> today(WidgetTester t) async =>
        (await t.runAsync(() => app.foodLog.entries(DateTime.now())))!;

    testWidgets('one tap on Log adds the whole meal to today', (t) async {
      await open(t);
      expect(find.text('255 kcal'), findsOneWidget);
      await tap(t, find.text('Log'));
      expect(await today(t), hasLength(2));
    });

    testWidgets('from Add food, a Saved Meal goes to its day and Meal Slot, is counted and can be undone', (t) async {
      final noon = DateTime(2026, 12, 12, 12);
      await open(t);
      final dinner = (await t.runAsync(app.foodLog.mealSlots))![2];
      await t.pumpWidget(ShadApp(
          theme: appTheme(),
          builder: appBuilder,
          home: FoodPickerScreen(app: app, day: day, slot: dinner.id, now: noon)));
      await settle(t);
      Future<List<FoodLogEntry>> logged() async => (await t.runAsync(() => app.foodLog.entries(day)))!;

      await tap(t, find.text('Saved Meals'));
      await tap(t, find.text('Log'));
      expect([for (final e in await logged()) e.slotId], [dinner.id, dinner.id]);
      await tap(t, find.text('Undo'));
      expect(await logged(), isEmpty);

      await tap(t, find.text('Breakfast').last); // the card opens the popup
      expect(find.text('Add to ${dinner.name}'), findsOneWidget);
      await tap(t, find.text('Add to ${dinner.name}'));
      expect(await logged(), hasLength(2));
      await tap(t, button('Back'));
      expect(find.text('Done · 2 added'), findsOneWidget);
    });

    testWidgets('options: log this meal without an unticked Food', (t) async {
      await open(t);
      await tap(t, button('Breakfast options'));
      expect(find.text('2 foods · 255 kcal'), findsOneWidget);
      await tap(t, find.text('Log this meal'));
      expect(find.text('2 of 2 foods'), findsOneWidget);
      await tap(t, find.text('Telur'));
      expect(find.text('1 of 2 foods'), findsOneWidget);
      await tap(t, find.textContaining('Add to '));
      expect([for (final e in await today(t)) e.foodName], ['Nasi']);
    });

    testWidgets('options: rename and delete', (t) async {
      await open(t);
      await tap(t, button('Breakfast options'));
      await tap(t, find.text('Rename'));
      await t.enterText(find.byType(EditableText), 'Sarapan');
      await tap(t, find.text('Save'));
      expect(find.text('Sarapan'), findsOneWidget);
      await tap(t, button('Sarapan options'));
      await tap(t, find.text('Delete Saved Meal'));
      await tap(t, find.text('Delete'));
      expect(find.text('Sarapan'), findsNothing);
    });

    testWidgets('edit Foods: change grams, remove one, save', (t) async {
      await open(t);
      await tap(t, button('Breakfast options'));
      await tap(t, find.text('Edit foods'));
      expect(find.text('Edit Saved Meal'), findsOneWidget);
      await tap(t, find.text('Nasi'));
      await t.enterText(find.byType(EditableText).last, '200');
      await tap(t, find.text('Save'));
      await tap(t, button('Remove Telur'));
      expect(find.text('200 g · 360 kcal'), findsOneWidget);
      await tap(t, find.text('Save meal'));
      final meal = (await t.runAsync(app.savedMeals.all))!.single;
      expect([for (final i in meal.items) (i.food.name, i.grams)], [('Nasi', 200.0)]);
    });

    testWidgets('Add food in the form starts at the Usual portion, not at the last logged amount', (t) async {
      await t.runAsync(() async {
        final soto = await app.nutrition.addFood('Soto', FoodSource.label, {Nutrient.energyKcal: 100}, usualGrams: 85);
        await app.foodLog.log(soto, grams: 250, at: DateTime(2026, 12, 1), slot: 1);
      });
      t.view.physicalSize = const Size(390, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      addTearDown(() => t.runAsync(app.close));
      await t.pumpWidget(ShadApp(theme: appTheme(), builder: appBuilder, home: SavedMealForm(app: app, meal: null)));
      await settle(t);
      await tap(t, find.text('+ Add food'));
      await tap(t, find.text('Soto'));
      expect(t.widget<EditableText>(find.byType(EditableText).last).controller.text, '85');
    });

    testWidgets('a new Saved Meal is built from what was logged today', (t) async {
      await open(t);
      await t.runAsync(() async {
        final tempe = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 200});
        await app.foodLog.log(tempe, grams: 50, at: DateTime.now(), slot: 0);
      });
      await tap(t, button('New Saved Meal'));
      await tap(t, find.text('Or build it from what you logged today'));
      expect(find.text('50 g · 100 kcal'), findsOneWidget);
      await t.enterText(find.byType(EditableText).first, 'Lunch');
      await tap(t, find.text('Save meal'));
      final meal = (await t.runAsync(app.savedMeals.all))!.firstWhere((m) => m.name == 'Lunch');
      expect((meal.items.single.food.name, meal.items.single.grams), ('Tempe', 50.0));
    });
  });
}
