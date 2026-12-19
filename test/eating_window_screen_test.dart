import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/eating_window/eating_window.dart';
import 'package:rep_plate/screens/eating_window_screen.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  final now = DateTime(2026, 12, 10, 8, 0);

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }

  Future<void> setUpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
  }

  testWidgets('the Eating Window screen: a preset sets the length, the switch turns it on', (tester) async {
    await setUpApp(tester);
    await tester.pumpWidget(ShadApp(home: EatingWindowScreen(app: app, now: now)));
    await settle(tester);
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.byKey(const Key('timeline')), findsNothing); // the fast only shows while the switch is on

    await tester.tap(find.text('20:4'));
    await settle(tester);
    expect(find.text('16:00'), findsOneWidget); // 12:00 + 4 h
    expect((await tester.runAsync(app.settings.read))!.eatingWindow.length, 240);

    await tester.tap(find.text('Eating Window').last);
    await settle(tester);
    expect((await tester.runAsync(app.settings.read))!.eatingWindowOn, isTrue);
    expect(find.byKey(const Key('timeline')), findsOneWidget);
    await tester.tap(find.text('Eating Window').last);
    await settle(tester);
    expect((await tester.runAsync(app.settings.read))!.eatingWindowOn, isFalse); // can be turned off
  });

  testWidgets('the Diary shows the window and the fast, and marks an entry outside it', (tester) async {
    await setUpApp(tester);
    await tester.runAsync(() async {
      final slot = (await app.foodLog.mealSlots()).first.id;
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 9, 21, 40), slot: slot); // outside 12-20
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 9, 13), slot: slot); // inside
    });

    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: now)));
    await settle(tester);
    expect(find.textContaining('Eating Window'), findsNothing); // off: nothing shows

    await tester.runAsync(() => app.settings.save(eatingWindowOn: true));
    await tester.tap(find.text('9'));
    await settle(tester);
    expect(find.text('Eating Window 12:00 – 20:00'), findsOneWidget); // not today: no fast
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Outside Eating Window'), findsOneWidget);

    await tester.tap(find.text('10'));
    await settle(tester);
    expect(find.text('Eating Window 12:00 – 20:00 · fasting 10:20'), findsOneWidget);
  });

  testWidgets('a window across midnight marks the right entries', (tester) async {
    await setUpApp(tester);
    await tester.runAsync(() async {
      final slot = (await app.foodLog.mealSlots()).first.id;
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.settings.save(eatingWindowOn: true, eatingWindow: const EatingWindow(start: 20 * 60, length: 8 * 60));
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 1), slot: slot); // inside
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: slot); // outside
    });
    await tester.pumpWidget(ShadApp(home: FoodTab(app: app, now: now)));
    await settle(tester);
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Outside Eating Window'), findsOneWidget);
  });
}
