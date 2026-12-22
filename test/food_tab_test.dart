import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/format.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:rep_plate/screens/ui.dart';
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

    expect(rich('Lunch · 200 kcal · 0 g sugar · 1 N/A'), findsOneWidget);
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
    expect(rich('Lunch · 100 kcal · 0 g sugar · 1 N/A'), findsOneWidget);

    await tester.tap(find.text('3'));
    await tester.runAsync(() => app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 3, 18), slot: lunch));
    await settle(tester);
    await settle(tester); // the reload chains queries; one settle can end before the last
    expect(rich('Lunch · 300 kcal · 0 g sugar · 2 N/A'), findsOneWidget); // updated without reopening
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
    expect(find.text('2 of 10'), findsOneWidget); // days logged, up to today
    expect(rich('250 kcal'), findsOneWidget); // daily average
    expect(find.text('Average per day, by week'), findsOneWidget);
    expect(find.text('Wk 2'), findsOneWidget);
    expect(find.text('Under target'), findsOneWidget);
    expect(find.text('Best streak'), findsOneWidget);
    expect(rich('1 day'), findsOneWidget); // Dec 3 and Dec 10 are apart
    expect(find.text('By Meal Slot'), findsNothing);
  });

  testWidgets('Stats, day: eaten, Calorie Target, macros and Meal Slot shares', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    late int target;
    await tester.runAsync(() async {
      await app.saveProfile(const Profile(
          sex: Sex.male,
          ageYears: 30,
          heightCm: 175,
          weightKg: 80,
          activity: ActivityLevel.sedentary,
          goal: Goal.maintain,
          rateKgPerWeek: 0));
      target = (await app.calorieTarget())!;
      final lunch = (await app.foodLog.mealSlots()).firstWhere((s) => s.name == 'Lunch').id;
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 100, Nutrient.proteinG: 10});
      await app.foodLog.log(rice, grams: 300, at: DateTime(2026, 12, 10, 12), slot: lunch);
    });

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);
    await tester.tap(find.text('Stats'));
    await settle(tester);
    await tester.tap(find.text('Day'));
    await settle(tester);
    expect(find.text('Today, Thu 10 Dec'), findsOneWidget);
    expect(rich('300 kcal'), findsOneWidget); // eaten
    expect(find.text('Calorie Target'), findsOneWidget);
    expect(find.textContaining('${formatAmount(target.toDouble())} kcal'), findsOneWidget);
    expect(find.bySemanticsLabel('Protein 30 of 160 g'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Carbs N/A')), findsOneWidget);
    expect(rich('300 kcal · 100%'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronRight)); // nothing after today
    await settle(tester);
    expect(find.text('Today, Thu 10 Dec'), findsOneWidget);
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

  /// Opens Add food over a page that shows "Diary", at 12:30, with Rice (logged today for Breakfast)
  /// and Soto ayam (never logged).
  Future<AppLayer> openAddFood(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.nutrition.addFood('Soto ayam', FoodSource.estimate, {Nutrient.energyKcal: 90});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 7), slot: 0);
    });
    await tester.pumpWidget(ShadApp(
      home: Builder(
        builder: (context) => Center(
          child: GestureDetector(
            onTap: () => pushScreen<void>(
                context, FoodPickerScreen(app: app, day: DateTime(2026, 12, 10), now: DateTime(2026, 12, 10, 12, 30))),
            child: const Text('Diary'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Diary'));
    await settle(tester);
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 400));
    return app;
  }

  /// Taps [target], then waits for the database and the animations.
  Future<void> tapAndWait(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await settle(tester);
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<List<FoodLogEntry>> entries(WidgetTester tester, AppLayer app) async =>
      (await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 12, 10))))!;

  testWidgets('Add food: Undo removes the add; Done shows the number added and closes', (tester) async {
    final app = await openAddFood(tester);
    expect(find.textContaining('Done'), findsNothing);
    await tapAndWait(tester, find.byIcon(LucideIcons.plus).first);
    expect(find.text('Rice added to Lunch'), findsOneWidget);
    expect(find.text('Done · 1 added'), findsOneWidget);
    expect(find.byIcon(LucideIcons.plus), findsOneWidget); // the Recent row shows a check; the saved Food keeps its plus

    await tapAndWait(tester, find.text('Undo'));
    expect(await entries(tester, app), hasLength(1));
    expect(find.textContaining('Done'), findsNothing);

    // A Food that was never logged, with one tap and then with an amount: both count.
    await tester.enterText(find.byType(EditableText), 'soto');
    await settle(tester);
    await tapAndWait(tester, find.byIcon(LucideIcons.plus).first);
    await tapAndWait(tester, find.text('Soto ayam'));
    await tester.enterText(find.byType(EditableText).first, '250');
    await tapAndWait(tester, find.text('Add to Lunch'));
    expect([for (final e in await entries(tester, app)) (e.foodName, e.grams, e.slotId)],
        [('Rice', 100.0, 0), ('Soto ayam', 100.0, 1), ('Soto ayam', 250.0, 1)]);
    expect(find.text('Soto ayam added to Lunch'), findsOneWidget);
    await tester.tap(find.text('Done · 2 added'));
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(find.text('Add food'), findsNothing);
  });

  testWidgets('Add food: results show source and last use; no results offers other ways', (tester) async {
    await openAddFood(tester);
    await tester.enterText(find.byType(EditableText), 'ri');
    await settle(tester);
    expect(find.text('1 food'), findsOneWidget);
    expect(find.text('Label'), findsOneWidget);
    expect(find.text('100 g · 200 kcal · last used today'), findsOneWidget);
    expect(find.text("Can't find it?"), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'ayam bakar madu');
    await settle(tester);
    expect(find.text('No food called “ayam bakar madu”'), findsOneWidget);
    expect(find.text('Scan the label'), findsOneWidget);
    expect(find.text('Estimate from a meal photo'), findsOneWidget);
    expect(find.byIcon(LucideIcons.scanBarcode), findsOneWidget);
    await tapAndWait(tester, find.text('Type it in'));
    expect(find.text('New Food'), findsOneWidget);
    await tapAndWait(tester, find.byIcon(LucideIcons.x).last);
    await tapAndWait(tester, find.byIcon(LucideIcons.x));
    expect(find.text('Recent'), findsOneWidget);
  });

  testWidgets('Add food: the Meal Slot popup shows the calories of each slot and changes the slot', (tester) async {
    final app = await openAddFood(tester);
    await tapAndWait(tester, find.text('Lunch'));
    expect(find.text('Add to which Meal Slot?'), findsOneWidget);
    expect(find.text('200 kcal logged'), findsOneWidget); // Breakfast
    expect(find.text("Nothing yet · picked because it's 12:30"), findsOneWidget);
    expect(find.text('Nothing yet'), findsNWidgets(2));
    await tapAndWait(tester, find.text('Dinner'));
    await tapAndWait(tester, find.byIcon(LucideIcons.plus).first);
    expect((await entries(tester, app)).last.slotId, 2);

    await tapAndWait(tester, find.text('Dinner'));
    expect(find.text('200 kcal logged'), findsNWidgets(2));
    expect(find.textContaining('picked because'), findsNothing);
    await tapAndWait(tester, find.text('Edit Meal Slots'));
    expect(find.text('Meal Slots'), findsOneWidget);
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
    expect(find.text('Logged today at 12:30 · 200 kcal per 100 g'), findsOneWidget);
    expect(find.text('Delete entry'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '200');
    await tester.pump();
    expect(find.textContaining('400', findRichText: true), findsOneWidget); // This entry: kcal
    await tester.tap(find.text('Save changes'));
    await settle(tester);
    expect((await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 12, 10))))!.single.grams, 200);
  });

  testWidgets('with large text the Skipped label grows once, not twice', (t) async {
    t.view.physicalSize = const Size(390, 1600);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => t.runAsync(app.close));
    await t.runAsync(() async {
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: 1);
      await app.foodLog.skip(DateTime(2026, 12, 10), 2);
    });
    await t.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle(t);
    expect(t.getRect(find.text('Skipped')).height, closeTo(12 * 1.5, 1));
  });
}
