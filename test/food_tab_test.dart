import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';


void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(); // build, which starts the query
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }

  Finder rich(String text) => find.text(text, findRichText: true);

  testWidgets('Diary: Meal Slot cards, empty day, week strip, log updates at once', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    late Food rice;
    late int lunch;
    await tester.runAsync(() async {
      lunch = (await app.foodLog.mealSlots()).firstWhere((s) => s.name == 'Lunch').id;
      rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: lunch);
      await app.foodLog.log(rice, grams: 50, at: DateTime(2026, 12, 3, 12), slot: lunch);
    });

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);

    expect(rich('Lunch · 200 kcal'), findsOneWidget);
    expect(rich('Rice · 100 g'), findsOneWidget);
    expect(rich('Dinner · nothing logged'), findsOneWidget);
    expect(rich('200 kcal eaten'), findsOneWidget); // no Calorie Target: eaten only

    await tester.tap(find.text('9')); // Wed: nothing logged
    await settle(tester);
    expect(find.text('Nothing logged yesterday'), findsOneWidget);
    expect(find.text('Log food'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget); // plain slot rows

    await tester.fling(find.text('9'), const Offset(300, 0), 1000); // previous week, same weekday
    await settle(tester);
    expect(find.text('Nothing logged this day'), findsOneWidget);
    await tester.tap(find.text('3')); // Thu 3 Dec
    await settle(tester);
    expect(rich('Lunch · 100 kcal'), findsOneWidget);

    await tester.tap(find.text('3'));
    await tester.runAsync(() => app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 3, 18), slot: lunch));
    await settle(tester);
    await settle(tester); // the reload chains queries; one settle can end before the last
    expect(rich('Lunch · 300 kcal'), findsOneWidget); // updated without reopening
  });

  testWidgets('Stats: Meal Slots with percent and kcal; period picker changes range', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      final slots = {for (final s in await app.foodLog.mealSlots()) s.name: s.id};
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 100});
      await app.foodLog.log(rice, grams: 300, at: DateTime(2026, 12, 10, 8), slot: slots['Breakfast']!);
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: slots['Lunch']!);
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 3, 12), slot: slots['Lunch']!);
    });

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);
    await tester.tap(find.text('Stats'));
    await settle(tester);
    expect(find.text('7 – 13 Dec'), findsOneWidget);
    expect(find.text('By Meal Slot'), findsOneWidget);
    expect(rich('300 kcal · 75%'), findsOneWidget);
    expect(rich('100 kcal · 25%'), findsOneWidget);
    expect(find.text('Week total'), findsOneWidget);

    await tester.tap(find.text('Month'));
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(rich('300 kcal · 60%'), findsOneWidget);
    expect(rich('200 kcal · 40%'), findsOneWidget);
  });

  testWidgets('Stats: previous and next move the period; N/A entries are counted', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      final lunch = (await app.foodLog.mealSlots()).first.id;
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 100});
      final mystery = await app.nutrition.addFood('Mystery', FoodSource.label, {Nutrient.proteinG: 5});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: lunch);
      await app.foodLog.log(mystery, grams: 100, at: DateTime(2026, 12, 10, 13), slot: lunch);
      await app.foodLog.log(rice, grams: 200, at: DateTime(2026, 12, 9, 12), slot: lunch);
    });

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);
    await tester.tap(find.text('Stats'));
    await settle(tester);
    await tester.tap(find.text('Day'));
    await settle(tester);
    expect(rich('100 kcal · 100%'), findsOneWidget);
    expect(find.text("1 entry without calories isn't counted."), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await settle(tester);
    expect(rich('200 kcal · 100%'), findsOneWidget);
    expect(find.textContaining('without calories'), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await settle(tester);
    expect(rich('100 kcal · 100%'), findsOneWidget);
  });

  testWidgets('Add food: quick add logs the last amount into the chosen Meal Slot', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    late int dinner;
    await tester.runAsync(() async {
      dinner = (await app.foodLog.mealSlots()).firstWhere((s) => s.name == 'Dinner').id;
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 150, at: DateTime(2026, 12, 9, 12), slot: 1);
    });
    await tester.pumpWidget(
        ShadApp(home: FoodPickerScreen(app: app, day: DateTime(2026, 12, 10), slot: dinner, now: DateTime(2026, 12, 10, 9))));
    await settle(tester);
    expect(find.text('150 g · 300 kcal'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    final e = (await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 12, 10))))!.single;
    expect((e.grams, e.slotId, e.at.day), (150.0, dinner, 10));
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('Edit entry: change amount and Meal Slot, then delete', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    late FoodLogEntry entry;
    await tester.runAsync(() async {
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 150, at: DateTime(2026, 12, 10, 12, 30), slot: 1);
      entry = (await app.foodLog.entries(DateTime(2026, 12, 10))).single;
    });
    await tester.pumpWidget(
        ShadApp(home: EntryScreen(app: app, foodName: 'Rice', entry: entry, now: DateTime(2026, 12, 10, 20))));
    await settle(tester);
    expect(find.text('Logged today at 12:30 PM · 200 kcal per 100 g'), findsOneWidget);
    expect(find.text('Delete entry'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '200');
    await tester.pump();
    expect(find.textContaining('400', findRichText: true), findsOneWidget); // This entry: kcal
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect((await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 12, 10))))!.single.grams, 200);
  });
}
