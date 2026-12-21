import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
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

  testWidgets('Diary: a total that leaves out N/A values says how many, also on a small screen with large text', (tester) async {
    final app = open(tester);
    await tester.runAsync(() async {
      final food = await app.nutrition.addFood('Teh manis', FoodSource.label,
          {Nutrient.energyKcal: 100, Nutrient.carbohydrateG: 25, Nutrient.sugarG: 24, Nutrient.fatG: 0});
      await app.foodLog.log(food, grams: 100, at: noon, slot: 0);
      await app.foodLog.log(food, grams: 100, at: noon, slot: 1);
      await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650, Nutrient.fatG: 30}, at: noon, slot: 0);
      await app.foodLog.quickAdd('Cake', {Nutrient.energyKcal: 300, Nutrient.fatG: 10}, at: noon, slot: 0);
    });
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: noon)));
    await settle(tester);
    // Carbs only: protein has no value at all, fat has them all, and sugar has its own line.
    expect(find.text('2 N/A'), findsOneWidget);
    expect(tester.getTopLeft(find.text('2 N/A')).dx, tester.getTopLeft(find.text('50 g')).dx);
    expect(tester.getTopLeft(find.text('50 g')).dy, tester.getTopLeft(find.text('40 g')).dy);
    expect(find.text('N/A'), findsOneWidget);
    expect(rich('Breakfast · 1,050 kcal · 24 g sugar · 2 N/A'), findsOneWidget);
    expect(rich('Lunch · 100 kcal · 24 g sugar'), findsOneWidget);

    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    expect(tester.takeException(), isNull);
    final marker = tester.getRect(find.text('2 N/A')), sugar = tester.getRect(find.text('48 g'));
    expect(marker.right, lessThanOrEqualTo(sugar.left));
    // The whole Meal Slot header is readable: its card is as high as its text.
    final header = find.textContaining('24 g sugar · 2 N/A', findRichText: true);
    await tester.scrollUntilVisible(header, 100,
        scrollable: find.descendant(of: find.byType(FoodDaily), matching: find.byType(Scrollable)).first);
    final text = tester.renderObject<RenderParagraph>(find.descendant(of: header, matching: find.byType(RichText), matchRoot: true));
    expect(text.didExceedMaxLines, isFalse);
    expect(text.size.height, greaterThanOrEqualTo(text.getMaxIntrinsicHeight(text.size.width)));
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
    expect(rich('Breakfast · 340 kcal · 0 g sugar · 1 N/A'), findsOneWidget);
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

  testWidgets('Sugar incomplete sheet: lists the day, and Add sugar opens the Food or Quick Add form', (tester) async {
    final app = open(tester);
    await tester.runAsync(() async {
      Future<Food> add(String name) => app.nutrition.addFood(name, FoodSource.tkpi, {Nutrient.energyKcal: 300});
      await app.foodLog.log(await add('Nasi uduk'), grams: 200, at: noon, slot: 0);
      final tempe = await add('Tempe goreng');
      await app.foodLog.log(tempe, grams: 100, at: noon, slot: 1);
      await app.foodLog.log(await add('Soto'), grams: 100, at: DateTime(2026, 12, 9, 12), slot: 1);
      await app.foodLog.deleteFood(tempe.id);
      await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 700}, at: noon, slot: 2);
    });
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: noon)));
    await settle(tester);
    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await settle(tester);
    }

    Finder focused() => find.byWidgetPredicate((w) => w is EditableText && w.focusNode.hasFocus);

    await tap(find.textContaining('Sugar incomplete ·'));
    expect(find.text('Sugar incomplete'), findsOneWidget);
    expect(find.text('These Foods and Quick Adds have no sugar value. They count as 0 g in your total.'), findsOneWidget);
    for (final (name, line) in [
      ('Nasi uduk', 'Breakfast · TKPI'),
      ('Tempe goreng', 'Lunch · TKPI'),
      ('Buffet', 'Dinner · Quick add'),
    ]) {
      expect(find.text(name), findsWidgets);
      expect(find.text(line), findsOneWidget);
    }
    expect(find.text('Soto'), findsNothing);
    expect(find.text('Add sugar'), findsNWidgets(3));

    // A Food: its form.
    await tap(find.text('Add sugar').first);
    expect(find.text('Edit food'), findsOneWidget);
    await tester.enterText(focused(), '4,5');
    await tap(find.text('Save changes'));
    expect(find.text('Breakfast · TKPI'), findsNothing);
    expect(find.text('Add sugar'), findsNWidgets(2));
    expect(find.text('9 g'), findsOneWidget); // the Diary behind the sheet

    // A deleted Food: only a value for this day.
    await tap(find.text('Add sugar').first);
    await tester.enterText(focused(), 'x');
    await tap(find.text('Save'));
    expect(find.text('Enter a number of 0 or more'), findsOneWidget);
    await tester.enterText(focused(), '1');
    await tap(find.text('Save'));
    expect(find.text('Lunch · TKPI'), findsNothing);
    expect(find.text('This Quick Add has no sugar value. It counts as 0 g in your total.'), findsOneWidget);

    // A Quick Add: its form. Blank stays "no value".
    await tap(find.text('Add sugar'));
    expect(find.text('Edit entry'), findsOneWidget);
    await tap(find.text('Save changes'));
    expect(find.text('Dinner · Quick add'), findsOneWidget);
    await tap(find.text('Add sugar'));
    await tester.enterText(focused(), '20');
    await tap(find.text('Save changes'));

    // Nothing is missing, so the sheet closes.
    expect(find.text('Close'), findsNothing);
    expect(find.textContaining('Sugar incomplete'), findsNothing);
    expect(find.text('30 g'), findsOneWidget);
  });

  testWidgets('Sugar incomplete sheet: Close leaves the day as it is', (tester) async {
    final app = open(tester);
    await tester.runAsync(() => app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 700}, at: noon, slot: 2));
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: noon)));
    await settle(tester);
    await tester.tap(find.textContaining('Sugar incomplete ·'));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Close'));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Close'), findsNothing);
    expect(find.text('Sugar incomplete · 1 Quick Add has no sugar value'), findsOneWidget);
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
