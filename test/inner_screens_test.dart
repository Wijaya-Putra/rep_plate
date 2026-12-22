import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  testWidgets('Food form checks the name, then saves', (t) async {
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(home: FoodFormScreen(app: app)));
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'Rice');
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect((await app.nutrition.foods()).map((f) => f.name), ['Rice']);
  });

  testWidgets('Entry screen logs a Food in grams', (t) async {
    final food = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 130});
    await t.pumpWidget(ShadApp(home: EntryScreen(app: app, foodName: food.name, food: food)));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText).first, '200');
    await t.tap(find.textContaining('Add to'));
    await t.pumpAndSettle();
    expect((await app.foodLog.entries(DateTime.now())).single.grams, 200);
  });

  /// The Food form on a phone of 600 × 914, with a keyboard of 300 when [keyboard].
  Future<void> form(WidgetTester t, Widget page, {bool keyboard = false}) async {
    t.view.physicalSize = const Size(600, 914);
    t.view.devicePixelRatio = 1;
    t.view.viewPadding = const FakeViewPadding(top: 48, bottom: 24);
    // Android takes the gesture bar out of the padding while the keyboard covers it.
    t.view.padding = FakeViewPadding(top: 48, bottom: keyboard ? 0 : 24);
    t.view.viewInsets = FakeViewPadding(bottom: keyboard ? 300 : 0);
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: page, builder: appBuilder));
    await t.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
      of: find.ancestor(of: find.text(label, skipOffstage: false), matching: find.byType(ShadInputFormField)).first,
      matching: find.byType(EditableText, skipOffstage: false));

  const tooMuchEnergy = 'Enter at most 900 kcal per 100 g', tooManyGrams = 'Enter at most 100 g per 100 g';

  testWidgets('Food form refuses more than 900 kcal or 100 g of a nutrient per 100 g', (t) async {
    await form(t, FoodFormScreen(app: app));
    await t.enterText(field('Name'), 'Rice');
    await t.enterText(field('Energy'), '12000');
    await t.enterText(field('Protein'), '100.5');
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect(find.text(tooMuchEnergy), findsOneWidget);
    expect(find.text(tooManyGrams), findsOneWidget);
    expect(await app.nutrition.foods(), isEmpty);

    await t.enterText(field('Energy'), '900');
    await t.enterText(field('Protein'), '100');
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect((await app.nutrition.foods()).single.per100g, {Nutrient.energyKcal: 900, Nutrient.proteinG: 100});
  });

  testWidgets('a stored Food above the limit opens, and Save shows the message', (t) async {
    final food = await app.nutrition.addFood('Old', FoodSource.label, {Nutrient.energyKcal: 12000});
    await form(t, FoodFormScreen(app: app, food: food));
    expect(find.text('12000'), findsOneWidget);
    expect(find.text(tooMuchEnergy), findsNothing);
    await t.tap(find.text('Save changes'));
    await t.pumpAndSettle();
    expect(find.text(tooMuchEnergy), findsOneWidget);
  });

  testWidgets('a bad value under Optional nutrients opens the section; milligrams have no such limit', (t) async {
    const draft = Food(0, 'Salt', FoodSource.label, {Nutrient.sodiumMg: 38758, Nutrient.sugarG: 250});
    await form(t, FoodFormScreen(app: app, draft: draft));
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect(find.text(tooManyGrams).hitTestable(), findsOneWidget);
    await t.enterText(field('Sugar'), '0');
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect((await app.nutrition.foods()).single.per100g, {Nutrient.sodiumMg: 38758, Nutrient.sugarG: 0});
  });

  testWidgets('a bad value that is scrolled out of view still blocks Save and comes back into view', (t) async {
    await form(t, FoodFormScreen(app: app, draft: const Food(0, 'Rice', FoodSource.label, {Nutrient.energyKcal: 12000})));
    await t.tap(find.text('Optional nutrients'));
    await t.pumpAndSettle();
    await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await t.pumpAndSettle();
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect(await app.nutrition.foods(), isEmpty);
    expect(find.text(tooMuchEnergy).hitTestable(), findsOneWidget);
  });

  testWidgets('with the keyboard open, Save sits on it and the form ends at Save', (t) async {
    await form(t, FoodFormScreen(app: app), keyboard: true);
    final bar = t.getRect(find.byType(AppBottomBar));
    expect(bar.bottom, 914 - 300);
    expect(t.getRect(find.byType(ShadForm)).bottom, bar.top);
  });

  testWidgets('a low screen with the keyboard open leaves its room to the form, not to Save', (t) async {
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    t.view.padding = t.view.viewPadding = const FakeViewPadding(top: 24);
    t.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: FoodFormScreen(app: app), builder: appBuilder));
    await t.pumpAndSettle();
    expect(find.byType(AppBottomBar), findsNothing);
    expect(t.getRect(find.byType(ShadForm)).bottom, 360 - 200);
    t.view.viewInsets = FakeViewPadding.zero;
    await t.pumpAndSettle();
    expect(find.byType(AppBottomBar), findsOneWidget);
  });

  testWidgets('the Servings of Edit food follow the typed calories and show the exact weight', (t) async {
    final food = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 500});
    await app.nutrition.addServing(food, '1 potong', 37.5, weighed: true);
    t.view.physicalSize = const Size(600, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: FoodFormScreen(app: app, food: food), builder: appBuilder));
    await t.pumpAndSettle();
    expect(find.text('37.5 g · 188 kcal'), findsOneWidget);
    await t.enterText(find.text('500'), '200');
    await t.pumpAndSettle();
    expect(find.text('37.5 g · 75 kcal'), findsOneWidget);
    await t.tap(find.text('+ Add serving'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText).at(1), '50');
    await t.pumpAndSettle();
    expect(find.text('≈ 100 kcal'), findsOneWidget);
  });
}
