import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/foods_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
  }

  Finder amount(String v) => find.byWidgetPredicate((w) => w is EditableText && w.controller.text == v);

  test('Usual portion saves on a Food', () async {
    final tempe = await app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 193});
    expect((await app.nutrition.foods()).single.usualGrams, isNull);
    await app.foodLog.editFood(tempe.id, 'Tempe', FoodSource.label, {Nutrient.energyKcal: 193},
        applyToPastEntries: false, usualGrams: 85);
    expect((await app.nutrition.foods()).single.usualGrams, 85);
  });

  testWidgets('Foods has the Saved Foods and Saved Meals tabs', (t) async {
    await t.runAsync(() => app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 193}));
    await t.pumpWidget(ShadApp(home: FoodsScreen(app: app)));
    await settle(t);
    expect(find.text('Saved Foods'), findsOneWidget);
    expect(find.text('Saved Meals'), findsOneWidget);
    expect(find.text('Tempe'), findsOneWidget);
    await t.tap(find.text('Saved Meals'));
    await settle(t);
    expect(find.text('Tempe'), findsNothing);
    expect(find.textContaining('Tap Log to add a whole meal'), findsOneWidget);
  });

  testWidgets('portion chips fill the amount in one tap', (t) async {
    final tempe = await t.runAsync(() => app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 193}));
    await t.runAsync(() => app.foodLog.editFood(tempe!.id, 'Tempe', FoodSource.label, {Nutrient.energyKcal: 193},
        applyToPastEntries: false, usualGrams: 85));
    final food = (await t.runAsync(() => app.nutrition.foods()))!.single;
    await t.pumpWidget(ShadApp(home: EntryScreen(app: app, foodName: food.name, food: food)));
    await settle(t);
    await t.tap(find.text('Grams'));
    await settle(t);
    expect(find.text('Usual 85 g'), findsOneWidget);
    await t.tap(find.text('150 g'));
    await t.pump();
    expect(amount('150'), findsOneWidget);
    await t.tap(find.text('Usual 85 g'));
    await t.pump();
    expect(amount('85'), findsOneWidget);
  });
}
