import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:rep_plate/screens/weekly_review_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  @override
  DateTime now() => DateTime(2026, 12, 13, 19); // a Sunday, the review time
}

void main() {
  const breakfast = 0, lunch = 1, dinner = 2;
  late AppLayer app;
  late Food rice;
  final day = DateTime(2026, 12, 11);
  DateTime at(int day, [int hour = 19]) => DateTime(2026, 12, day, hour);

  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: _Clock());
    rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
  });
  tearDown(() => app.close());

  group('the skip', () {
    test('is per day and Meal Slot, and the user can undo it', () async {
      var notified = 0;
      app.addListener(() => notified++);
      await app.foodLog.skip(at(11, 21), dinner);
      await app.foodLog.skip(day, dinner); // again: no change
      expect(notified, 2);
      expect(await app.foodLog.skippedOn(at(11, 8)), {dinner});
      expect(await app.foodLog.skippedOn(at(10)), isEmpty);
      expect(await app.foodLog.skippedOn(at(12)), isEmpty);

      await app.foodLog.undoSkip(at(11, 8), dinner);
      expect(notified, 3);
      expect(await app.foodLog.skippedOn(day), isEmpty);
    });

    test('is refused for a Meal Slot with food', () async {
      await app.foodLog.log(rice, grams: 100, at: at(11), slot: dinner);
      await expectLater(app.foodLog.skip(day, dinner), throwsStateError);
      expect(await app.foodLog.skippedOn(day), isEmpty);
    });

    test('stays cleared after the added entry is deleted', () async {
      await app.foodLog.skip(day, dinner);
      await app.foodLog.delete(await app.foodLog.log(rice, grams: 100, at: at(11), slot: dinner));
      expect(await app.foodLog.skippedOn(day), isEmpty);
    });
  });

  group('adding an entry clears only the skip of its day and Meal Slot:', () {
    // Every way puts one entry into Dinner of 11 Dec.
    final ways = <String, Future<void> Function()>{
      'a Food': () => app.foodLog.log(rice, grams: 100, at: at(11), slot: dinner),
      'a Serving': () async => app.foodLog.logServing(rice, await app.nutrition.addServing(rice, 'plate', 150, weighed: false),
          count: 1, at: at(11), slot: dinner),
      'a one-tap add': () async =>
          app.foodLog.logPick((await app.foodLog.foodPicks()).single, at: at(11), slot: dinner),
      'a Quick Add': () => app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: at(11), slot: dinner),
      'a Saved Meal': () async =>
          app.savedMeals.log(await app.savedMeals.create('Usual', [(rice.id, 150.0)]), at: at(11), slot: dinner),
      'a reviewed meal photo': () => app.foodLog.logMade(() async => [(rice, 150.0)], at: at(11), slot: dinner),
      'a copied meal': () async {
        await app.foodLog.log(rice, grams: 100, at: at(9, 12), slot: lunch);
        await app.foodLog.copyMeal(from: at(9), fromSlot: lunch, to: day, toSlot: dinner);
      },
      'a copied day': () async {
        await app.foodLog.log(rice, grams: 100, at: at(9), slot: dinner);
        await app.foodLog.copyDay(from: at(9), to: day);
      },
      'an entry moved from another Meal Slot': () async {
        final id = await app.foodLog.log(rice, grams: 100, at: at(11, 8), slot: 3);
        await app.foodLog.update(id, grams: 100, at: at(11, 8), slot: dinner);
      },
      'an entry moved from another day': () async {
        final id = await app.foodLog.log(rice, grams: 100, at: at(9), slot: dinner);
        await app.foodLog.update(id, grams: 100, at: at(11), slot: dinner);
      },
      'a Serving entry that moves': () async {
        final plate = await app.nutrition.addServing(rice, 'plate', 150, weighed: false);
        final id = await app.foodLog.logServing(rice, plate, count: 1, at: at(9), slot: 3);
        await app.foodLog.updateServingCount(id, count: 1, at: at(11), slot: dinner);
      },
      'a Quick Add that moves': () async {
        final id = await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: at(9), slot: 3);
        await app.foodLog.updateQuickAdd(id, 'Buffet', {Nutrient.energyKcal: 650}, at: at(11), slot: dinner);
      },
    };
    for (final MapEntry(key: name, value: add) in ways.entries) {
      test(name, () async {
        await app.foodLog.skip(day, dinner);
        await app.foodLog.skip(day, lunch);
        await app.foodLog.skip(at(10), dinner);
        await add();
        expect([for (final e in await app.foodLog.entries(day)) e.slotId], [dinner]);
        expect(await app.foodLog.skippedOn(day), {lunch});
        expect(await app.foodLog.skippedOn(at(10)), {dinner});
      });
    }
  });

  group('Undo of an add', () {
    Future<int> add([int slot = dinner]) => app.foodLog.log(rice, grams: 100, at: at(11), slot: slot);

    test('brings the skip back and tells listeners once', () async {
      await app.foodLog.skip(day, dinner);
      final id = await add();
      var notified = 0;
      app.addListener(() => notified++);
      await app.foodLog.undoAdd([id]);
      expect(await app.foodLog.entries(day), isEmpty);
      expect(await app.foodLog.skippedOn(day), {dinner});
      expect(notified, 1);
    });

    test('of a whole Saved Meal brings the skip back', () async {
      await app.foodLog.skip(day, dinner);
      final ids = await app.foodLog.logAll([(rice, 100), (rice, 50)], at: at(11), slot: dinner);
      await app.foodLog.undoAdd(ids);
      expect(await app.foodLog.skippedOn(day), {dinner});
    });

    for (final reversed in [true, false]) {
      test('of two adds, ${reversed ? 'last' : 'first'} one first: the skip is back when the Meal Slot is empty', () async {
        await app.foodLog.skip(day, dinner);
        final ids = [await add(), await add()];
        final order = reversed ? ids.reversed.toList() : ids;
        await app.foodLog.undoAdd([order.first]);
        expect(await app.foodLog.skippedOn(day), isEmpty);
        await app.foodLog.undoAdd([order.last]);
        expect(await app.foodLog.skippedOn(day), {dinner});
      });
    }

    test('makes no skip where there was none', () async {
      await app.foodLog.undoAdd([await add()]);
      expect(await app.foodLog.skippedOn(day), isEmpty);
      // The skip ended with an entry that the user deleted later.
      await app.foodLog.skip(day, dinner);
      await app.foodLog.delete(await add());
      await app.foodLog.undoAdd([await add()]);
      expect(await app.foodLog.skippedOn(day), isEmpty);
    });

    test('makes no skip for a removed Meal Slot', () async {
      await app.foodLog.skip(day, dinner);
      final id = await add();
      await app.foodLog.removeMealSlot(dinner, moveTo: lunch);
      await app.foodLog.undoAdd([id]);
      expect(await app.foodLog.skippedOn(day), isEmpty);
    });
  });

  test('removing a Meal Slot removes its skips; entries that move clear the skips of their new slot', () async {
    await app.foodLog.log(rice, grams: 100, at: at(11), slot: lunch);
    await app.foodLog.skip(at(10), lunch);
    await app.foodLog.skip(at(10), dinner);
    await app.foodLog.skip(at(11), dinner);

    await app.foodLog.removeMealSlot(lunch, moveTo: dinner);

    expect(await app.foodLog.skippedOn(at(10)), {dinner});
    expect(await app.foodLog.skippedOn(at(11)), isEmpty);
    expect(await app.foodLog.entryCount(dinner), 1);
  });

  test('deleting food entries deletes the skips, in the date range only', () async {
    await app.foodLog.skip(at(9), dinner);
    await app.foodLog.skip(at(11), dinner);
    final range = (from: at(11), to: at(11));
    expect(await app.dataDeletion.count({DeleteCategory.foodEntries}, range: range), {DeleteCategory.foodEntries: 1});
    await app.dataDeletion.delete({DeleteCategory.foodEntries}, range: range);
    expect(await app.foodLog.skippedOn(at(11)), isEmpty);
    expect(await app.foodLog.skippedOn(at(9)), {dinner});
    await app.dataDeletion.delete({DeleteCategory.workouts});
    expect(await app.foodLog.skippedOn(at(9)), {dinner});
    await app.dataDeletion.deleteAll();
    expect(await app.foodLog.skippedOn(at(9)), isEmpty);
  });

  test('a backup keeps the skips, and an import replaces the old ones', () async {
    await app.foodLog.skip(day, dinner);
    final phone = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(phone.close);
    await phone.foodLog.skip(at(9), breakfast);
    await phone.backup.import(await app.backup.export());
    expect(await phone.foodLog.skippedOn(day), {dinner});
    expect(await phone.foodLog.skippedOn(at(9)), isEmpty);
  });

  test('the Weekly Review has the skipped Meal Slots of its week, in the order of the user', () async {
    for (final (d, slot) in [(6, dinner), (7, dinner), (8, breakfast), (13, breakfast), (14, lunch)]) {
      await app.foodLog.skip(at(d), slot);
    }
    await app.foodLog.skip(at(9), lunch);
    await app.foodLog.log(rice, grams: 100, at: at(9), slot: lunch); // cleared: not counted
    final r = await app.weeklyReview.current();
    expect([for (final (:slot, :days) in r.skipped) (slot.name, days.map((d) => d.day).join(' '))], [
      ('Breakfast', '8 13'),
      ('Dinner', '7'),
    ]);
    expect(r.skippedCount, 3);
    expect(r.loggedDays, 1); // a day with only a skip has no log
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ShadApp(home: screen));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await settle(tester);
  }

  for (final dayEmpty in [true, false]) {
    testWidgets('skip a Meal Slot and undo it on ${dayEmpty ? 'an empty day' : 'a day with food'}', (tester) async {
      if (!dayEmpty) {
        await tester.runAsync(() => app.foodLog.log(rice, grams: 100, at: at(11, 8), slot: breakfast));
      }
      await open(tester, FoodDaily(app: app, now: at(11, 20)));
      expect(find.text('Skipped'), findsNothing);

      await tap(tester, find.bySemanticsLabel('Dinner options'));
      expect(find.text('Counts as skipped, not as forgotten'), findsOneWidget);
      expect(find.text('Adding a food to a skipped Meal Slot clears the skip.'), findsOneWidget);
      await tap(tester, find.text('Skip Dinner'));
      expect(find.text('Skip Dinner'), findsNothing); // the sheet closes
      expect(find.text('Skipped'), findsOneWidget);
      expect(find.textContaining('Dinner · nothing logged', findRichText: true), findsNothing);

      await tap(tester, find.bySemanticsLabel('Dinner options'));
      expect(find.text('Skip Dinner'), findsNothing);
      await tap(tester, find.text('Undo skip'));
      expect(find.text('Skipped'), findsNothing);
    });
  }

  testWidgets('adding food takes the Skipped label away', (tester) async {
    await tester.runAsync(() => app.foodLog.skip(day, dinner));
    await open(tester, FoodDaily(app: app, now: at(11, 20)));
    expect(find.text('Skipped'), findsOneWidget);
    await tester.runAsync(() => app.foodLog.log(rice, grams: 100, at: at(11), slot: dinner));
    await settle(tester);
    expect(find.text('Skipped'), findsNothing);
  });

  testWidgets('Add food: Undo brings the skip back', (tester) async {
    await tester.runAsync(() => app.foodLog.skip(day, dinner));
    await open(tester, FoodPickerScreen(app: app, day: day, slot: dinner, now: at(11, 20)));
    await tap(tester, find.byIcon(LucideIcons.plus).first);
    expect(await tester.runAsync(() => app.foodLog.skippedOn(day)), isEmpty);
    await tap(tester, find.text('Undo'));
    expect(await tester.runAsync(() => app.foodLog.skippedOn(day)), {dinner});
  });

  testWidgets('skip is off for a Meal Slot with food', (tester) async {
    await tester.runAsync(() => app.foodLog.log(rice, grams: 100, at: at(11), slot: dinner));
    await open(tester, FoodDaily(app: app, now: at(11, 20)));
    await tap(tester, find.bySemanticsLabel('Dinner options'));
    expect(find.text('Only an empty Meal Slot can be skipped'), findsOneWidget);
    await tap(tester, find.text('Skip Dinner'));
    expect(find.text('Skip Dinner'), findsOneWidget); // the sheet stays
  });

  testWidgets('the Weekly Review shows the count for each Meal Slot', (tester) async {
    await tester.runAsync(() async {
      await app.foodLog.skip(at(8), breakfast);
      await app.foodLog.skip(at(9), breakfast);
      await app.foodLog.skip(at(7), dinner);
    });
    await open(tester, WeeklyReviewScreen(app: app));
    expect(find.text('Skipped Meal Slots'), findsOneWidget);
    expect(find.text('Breakfast × 2, Dinner × 1'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}
