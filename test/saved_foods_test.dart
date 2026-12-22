import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/saved_foods_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  testWidgets('Saved Foods lists the Foods and opens one to edit', (t) async {
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
      }
      await t.pumpAndSettle();
    }

    await t.runAsync(() => app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 193}));
    await t.pumpWidget(ShadApp(home: SavedFoodsScreen(app: app)));
    await settle();
    expect(find.text('193 kcal per 100 g'), findsOneWidget);
    await t.tap(find.text('Tempe'));
    await settle();
    expect(find.byType(FoodFormScreen), findsOneWidget);
    expect(find.text('Edit food'), findsOneWidget);
  });

  testWidgets('Add food lists a saved Food that was never logged, with one-tap add', (t) async {
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
      }
    }

    await t.runAsync(() => app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 193}));
    await t.pumpWidget(ShadApp(home: ShadToaster(child: FoodPickerScreen(app: app))));
    await settle();
    expect(find.text('Saved Foods'), findsOneWidget);
    await t.tap(find.bySemanticsLabel(RegExp('^Quick add Tempe')));
    await settle();
    expect((await t.runAsync(() => app.foodLog.entries(DateTime.now())))!.single.foodName, 'Tempe');
    await t.pump(const Duration(seconds: 10)); // The toast timer ends.
    await t.pumpAndSettle();
  });

  testWidgets('with the keyboard open, the "added" message stays above the Done bar', (t) async {
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    t.view.physicalSize = const Size(600, 914);
    t.view.devicePixelRatio = 1;
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(t.view.reset);
    await t.runAsync(() => app.nutrition.addFood('Tempe', FoodSource.label, {Nutrient.energyKcal: 193}));
    await t.pumpWidget(ShadApp(theme: appTheme(), home: FoodPickerScreen(app: app), builder: appBuilder));
    await settle();
    await t.enterText(find.byType(EditableText), 'tempe');
    await settle();
    await t.tap(find.bySemanticsLabel(RegExp('^Quick add Tempe')));
    await settle();
    final bar = t.getRect(find.byType(AppBottomBar));
    expect(bar.bottom, 914 - 300);
    expect(t.getRect(find.byType(ShadToast)).bottom, lessThanOrEqualTo(bar.top));
    await t.pump(const Duration(seconds: 10)); // The toast timer ends.
    await t.pumpAndSettle();
  });
}
