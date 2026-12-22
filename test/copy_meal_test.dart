import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  late Food rice;
  final today = DateTime(2026, 12, 11);
  DateTime at(int day, [int hour = 12]) => DateTime(2026, 12, day, hour);

  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<void> addRice() async =>
      rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});

  test('recent days are the last 4 days with food before a day, newest first', () async {
    await addRice();
    for (final d in [DateTime(2026, 11, 1), at(2), at(3), at(5), at(8), at(10), at(11)]) {
      await app.foodLog.log(rice, grams: 100, at: d, slot: 1);
    }
    expect((await app.foodLog.recentDays(today)).map((d) => d.day.day), [10, 8, 5, 3]);
    expect(await app.foodLog.recentDays(DateTime(2026, 11, 1)), isEmpty);
    expect(await app.foodLog.recentDays(DateTime(2027, 2, 1)), isEmpty); // more than 30 days ago
  });

  test('copy a meal: one Meal Slot, with values, Servings and Quick Adds, into another slot and day', () async {
    await addRice();
    final serving = await app.nutrition.addServing(rice, 'plate', 150, weighed: false);
    await app.foodLog.logServing(rice, serving, count: 2, at: at(10, 12), slot: 1);
    await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: at(10, 13), slot: 1);
    await app.foodLog.log(rice, grams: 100, at: at(10, 8), slot: 0);

    await app.foodLog.copyMeal(from: at(10), fromSlot: 1, to: today, toSlot: 2);

    final copies = await app.foodLog.entries(today);
    expect([for (final e in copies) (e.foodName, e.slotId, e.at, e.amount(Nutrient.energyKcal), e.isQuickAdd)], [
      ('Rice', 2, at(11, 12), 600, false),
      ('Buffet', 2, at(11, 13), 650, true),
    ]);
    expect(copies.first.amountText, '2 × plate (300 g)');
    expect(await app.foodLog.entries(at(10)), hasLength(3)); // the source stays
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: at(11, 9))));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await settle(tester);
  }

  Finder rich(String text) => find.text(text, findRichText: true);

  testWidgets('calendar popup: open any day, then go to today', (tester) async {
    await tester.runAsync(() async {
      await addRice();
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 11, 20), slot: 1);
    });
    await open(tester);

    await tap(tester, find.bySemanticsLabel('Pick a day'));
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Food logged'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Next month')); // no future month
    await tap(tester, find.bySemanticsLabel('12 December')); // no future day
    expect(find.text('December 2026'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Previous month'));
    expect(find.bySemanticsLabel('20 November, food logged'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('20 November, food logged'));
    expect(rich('Lunch · 200 kcal · 0 g sugar · 1 N/A'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Pick a day'));
    expect(find.text('November 2026'), findsOneWidget);
    await tap(tester, find.text('Go to today'));
    expect(find.text('Nothing logged today'), findsOneWidget);
  });

  testWidgets('copy a meal: choose the source, see the target, copy', (tester) async {
    await tester.runAsync(() async {
      await addRice();
      await app.foodLog.log(rice, grams: 100, at: at(10, 8), slot: 0);
      await app.foodLog.log(rice, grams: 150, at: at(10, 19), slot: 2);
      await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: at(10, 20), slot: 2);
      await app.foodLog.log(rice, grams: 50, at: at(9, 19), slot: 2);
    });
    await open(tester);

    await tap(tester, find.bySemanticsLabel('Dinner options'));
    await tap(tester, find.text('Copy a meal into Dinner'));
    expect(find.text('Copy a meal'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Rice, Buffet · 950 kcal'), findsOneWidget);
    expect(find.text('Dinner · today'), findsOneWidget);
    expect(find.text('Copy 2 foods'), findsOneWidget); // the same Meal Slot is chosen first

    await tap(tester, find.text('Wed 9'));
    expect(find.text('Rice · 100 kcal'), findsOneWidget);
    expect(find.text('Copy 1 food'), findsOneWidget);
    await tap(tester, find.text('Yesterday'));
    await tap(tester, find.text('Rice · 200 kcal')); // Breakfast
    expect(find.text('Copy 1 food'), findsOneWidget);

    await tap(tester, find.text('Dinner · today')); // change the target
    await tap(tester, find.text('Lunch · today'));
    await tap(tester, find.text('Copy 1 food'));

    expect(find.text('Copy a meal'), findsNothing);
    expect(rich('Lunch · 200 kcal · 0 g sugar · 1 N/A'), findsOneWidget);
  });

  testWidgets('no copy when the last days have no food', (tester) async {
    await open(tester);
    await tap(tester, find.bySemanticsLabel('Dinner options'));
    expect(find.text('No food in the last 30 days'), findsOneWidget);
    await tap(tester, find.text('Copy a meal into Dinner'));
    expect(find.text('Copy a meal'), findsNothing);
    expect(find.text('Copy a meal into Dinner'), findsOneWidget); // the sheet stays
  });

  testWidgets('Meal Slot options: copy adds to a Meal Slot that has food', (tester) async {
    await tester.runAsync(() async {
      await addRice();
      await app.foodLog.log(rice, grams: 100, at: at(10, 12), slot: 1);
      await app.foodLog.log(rice, grams: 50, at: at(11, 8), slot: 1);
    });
    await open(tester);
    await tap(tester, find.bySemanticsLabel('Lunch options'));
    await tap(tester, find.text('Copy a meal into Lunch'));
    expect(find.text('Lunch · today'), findsOneWidget);
    await tap(tester, find.text('Copy 1 food'));
    expect(rich('Lunch · 300 kcal · 0 g sugar · 2 N/A'), findsOneWidget);
  });

  testWidgets('Meal Slot options: save the entries as a Saved Meal', (tester) async {
    await tester.runAsync(() async {
      await addRice();
      await app.foodLog.log(rice, grams: 150, at: at(11, 12), slot: 1);
      await app.foodLog.log(rice, grams: 40, at: at(11, 8), slot: 0);
      await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: at(11, 13), slot: 1);
    });
    await open(tester);
    await tap(tester, find.bySemanticsLabel('Lunch options'));
    expect(find.text('Fri 11 Dec'), findsOneWidget);
    expect(find.text('1 food · Quick Adds are left out'), findsOneWidget);

    await tap(tester, find.text('Save as Saved Meal'));
    expect(find.text('New Saved Meal'), findsOneWidget);
    expect(find.text('150 g · 300 kcal'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'My lunch');
    await tap(tester, find.text('Save meal'));

    final meal = (await tester.runAsync(app.savedMeals.all))!.single;
    expect((meal.name, meal.items.single.food.name, meal.items.single.grams), ('My lunch', 'Rice', 150.0));
    expect(find.text('Saved My lunch'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
  });

  testWidgets('Meal Slot options: save is off for an empty Meal Slot', (tester) async {
    await open(tester);
    await tap(tester, find.bySemanticsLabel('Dinner options'));
    expect(find.text('Needs at least one food in Dinner'), findsOneWidget);
    await tap(tester, find.text('Save as Saved Meal'));
    expect(find.text('New Saved Meal'), findsNothing);
    expect(find.text('Save as Saved Meal'), findsOneWidget); // the sheet stays
  });
}
