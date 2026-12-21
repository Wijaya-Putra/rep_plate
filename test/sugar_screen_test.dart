import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'shell_test.dart' show profile;

void main() {
  final noon = DateTime(2026, 12, 10, 12);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
  }

  AppLayer open(WidgetTester tester, {Size size = const Size(390, 1100)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    return app;
  }

  Finder rich(String text) => find.text(text, findRichText: true);
  Color? colorOf(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style?.color;

  testWidgets('Diary: the number row, sugar on each Meal Slot, and amber over the Sugar Target', (tester) async {
    final app = open(tester);
    late Food tea;
    await tester.runAsync(() async {
      tea = await app.nutrition.addFood('Teh manis', FoodSource.label, {
        Nutrient.energyKcal: 100,
        Nutrient.carbohydrateG: 30,
        Nutrient.sugarG: 24,
        Nutrient.proteinG: 11,
        Nutrient.fatG: 12,
      });
      await app.foodLog.log(tea, grams: 100, at: noon, slot: 0);
      await app.foodLog.log(tea, grams: 100, at: noon, slot: 1);
    });
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: noon)));
    await settle(tester);

    final labels = ['Carbs', 'Sugar · limit 50', 'Protein', 'Fat'];
    final values = ['60 g', '48 g', '22 g', '24 g'];
    for (final (i, label) in labels.indexed) {
      expect(tester.getTopLeft(find.text(label)).dx, tester.getTopLeft(find.text(values[i])).dx, reason: label);
      if (i > 0) {
        expect(tester.getTopLeft(find.text(label)).dx, greaterThan(tester.getTopLeft(find.text(labels[i - 1])).dx));
      }
    }
    expect(colorOf(tester, '48 g'), AppColors.ink);
    expect(rich('Breakfast · 100 kcal · 24 g sugar'), findsOneWidget);
    expect(rich('Lunch · 100 kcal · 24 g sugar'), findsOneWidget);
    expect(find.textContaining('Sugar incomplete'), findsNothing);

    await tester.runAsync(() => app.foodLog.log(tea, grams: 50, at: noon, slot: 1));
    await settle(tester);
    expect(colorOf(tester, '60 g'), isNotNull);
    expect(find.text('60 g'), findsOneWidget); // sugar; carbs are 75 g now
    expect(colorOf(tester, '60 g'), AppColors.warningDeep);
    expect(colorOf(tester, 'Sugar · limit 50'), AppColors.warningDeep);

    await tester.runAsync(() => app.settings.save(sugarTargetG: 80));
    await settle(tester);
    expect(colorOf(tester, '60 g'), AppColors.ink);
    expect(find.text('Sugar · limit 80'), findsOneWidget);
  });

  testWidgets('Diary: "Sugar incomplete" says how many Foods and Quick Adds have no sugar value', (tester) async {
    final app = open(tester);
    await tester.runAsync(() async {
      final uduk = await app.nutrition.addFood('Nasi uduk', FoodSource.tkpi, {Nutrient.energyKcal: 340});
      await app.foodLog.log(uduk, grams: 100, at: noon, slot: 0);
    });
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: noon)));
    await settle(tester);
    expect(find.text('Sugar incomplete · 1 Food has no sugar value'), findsOneWidget);
    expect(rich('Breakfast · 340 kcal · 0 g sugar'), findsOneWidget);
    expect(find.text('0 g'), findsOneWidget); // the sugar of the day
    expect(find.text('N/A'), findsNWidgets(3)); // carbs, protein and fat have no value at all

    await tester.runAsync(() async {
      final tempe = await app.nutrition.addFood('Tempe', FoodSource.tkpi, {Nutrient.energyKcal: 190});
      await app.foodLog.log(tempe, grams: 100, at: noon, slot: 1);
    });
    await settle(tester);
    expect(find.text('Sugar incomplete · 2 Foods have no sugar value'), findsOneWidget);

    await tester.runAsync(() => app.foodLog.quickAdd('', {Nutrient.energyKcal: 500}, at: noon, slot: 2));
    await settle(tester);
    expect(find.text('Sugar incomplete · 2 Foods and 1 Quick Add have no sugar value'), findsOneWidget);
  });

  testWidgets('Profile and Goal: the Sugar Target starts at 50 g and is saved', (tester) async {
    final app = open(tester);
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(ShadApp(home: ProfileScreen(app: app, initial: profile)));
    await settle(tester);
    final field = find.widgetWithText(ShadInputFormField, 'Sugar Target (daily limit)');
    final input = find.descendant(of: field, matching: find.byType(EditableText));
    expect(tester.widget<EditableText>(input).controller.text, '50');
    expect(find.textContaining('Default 50 g.'), findsOneWidget);

    await tester.enterText(input, '0');
    await tester.tap(find.widgetWithText(AppButton, 'Save'));
    await settle(tester);
    expect(find.text('Enter a whole number from 1 to 500'), findsOneWidget);
    expect((await tester.runAsync(app.settings.read))!.sugarTargetG, 50);

    await tester.enterText(input, '35');
    await tester.tap(find.widgetWithText(AppButton, 'Save'));
    await settle(tester);
    expect((await tester.runAsync(app.settings.read))!.sugarTargetG, 35);
  });
}
