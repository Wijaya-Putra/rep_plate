import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('Daily: today expanded, older collapsed, arrows change month, log updates at once', (tester) async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    late Food rice;
    late int lunch;
    await tester.runAsync(() async {
      lunch = (await app.foodLog.mealSlots()).firstWhere((s) => s.name == 'Lunch').id;
      rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: lunch);
      await app.foodLog.log(rice, grams: 50, at: DateTime(2026, 12, 3, 12), slot: lunch);
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 11, 20, 12), slot: lunch);
    });
    Future<void> settle() async {
      await tester.pump(); // build, which starts the query
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Thu 10 Dec'), findsOneWidget);
    expect(find.text('Thu 3 Dec'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget); // only today's entries show
    expect(find.text('200 kcal'), findsNWidgets(2)); // day total + entry kcal

    await tester.tap(find.text('Thu 3 Dec'));
    await tester.pump();
    expect(find.text('Lunch'), findsNWidgets(2));

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await settle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Fri 20 Nov'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await settle();
    await tester.runAsync(() => app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 18), slot: lunch));
    await settle();
    expect(find.text('400 kcal'), findsOneWidget); // today total updated without reopening
  });

  testWidgets('Stats: ranked Meal Slots with percent and kcal; period picker changes range', (tester) async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      final slots = {for (final s in await app.foodLog.mealSlots()) s.name: s.id};
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 100});
      await app.foodLog.log(rice, grams: 300, at: DateTime(2026, 12, 10, 8), slot: slots['Breakfast']!);
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: slots['Lunch']!);
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 3, 12), slot: slots['Lunch']!);
    });
    Future<void> settle() async {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle();
    await tester.tap(find.text('Stats'));
    await settle();
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('75 %'), findsOneWidget);
    expect(find.text('300 kcal'), findsOneWidget);
    expect(find.text('25 %'), findsOneWidget);

    await tester.tap(find.text('Month'));
    await settle();
    expect(find.text('60 %'), findsOneWidget);
    expect(find.text('200 kcal'), findsOneWidget);
  });

  testWidgets('Stats: previous and next move the period; N/A entries are counted', (tester) async {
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
    Future<void> settle() async {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: DateTime(2026, 12, 10))));
    await settle();
    await tester.tap(find.text('Stats'));
    await settle();
    expect(find.text('100 kcal'), findsOneWidget);
    expect(find.text('1 N/A left out'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await settle();
    expect(find.text('200 kcal'), findsOneWidget);
    expect(find.textContaining('N/A left out'), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.chevronRight));
    await settle();
    expect(find.text('100 kcal'), findsOneWidget);
  });
}
