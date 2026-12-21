import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  final today = DateTime(2026, 12, 11); // Friday
  late AppLayer app;

  Future<void> drink(int day, double sugar, {int month = 12}) => app.foodLog.quickAdd(
      'Es teh', {Nutrient.energyKcal: 100, Nutrient.sugarG: sugar}, at: DateTime(2026, month, day, 9), slot: 0);
  Future<void> noValue(int day) =>
      app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 800}, at: DateTime(2026, 12, day, 12), slot: 1);

  /// Mon 40, Tue 70 in two entries, Wed exactly 50, Thu no sugar value, Fri 60; one more in the week before.
  Future<void> week() async {
    await drink(3, 90);
    await drink(7, 40);
    await drink(8, 30);
    await drink(8, 40);
    await drink(9, 50);
    await noValue(10);
    await drink(11, 60);
    await drink(11, 80, month: 11);
  }

  group('AppLayer', () {
    setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
    tearDown(() => app.close());

    test('week: daily average, days over the Sugar Target, and one value for each day', () async {
      await week();
      final s = await app.sugarStats(FoodPeriod.week, today, today: today);
      expect([for (final (d, sugar) in s.days) (d.day, sugar?.grams)],
          [(7, 40), (8, 70), (9, 50), (10, 0), (11, 60), (12, null), (13, null)]);
      expect(s.average, 44); // 220 g over the 5 days with an entry; a missing value is 0 g
      expect(s.daysOver, 2); // 50 g is not over a limit of 50 g
      expect(s.daysIncomplete, 1);

      await app.settings.save(sugarTargetG: 30);
      final low = await app.sugarStats(FoodPeriod.week, today, today: today);
      expect((low.limit, low.daysOver), (30, 4));
    });

    test('day and month count their own days', () async {
      await week();
      final day = await app.sugarStats(FoodPeriod.day, DateTime(2026, 12, 8), today: today);
      expect((day.days.length, day.average, day.daysOver), (1, 70, 1));
      final month = await app.sugarStats(FoodPeriod.month, today, today: today);
      expect((month.days.length, month.daysOver), (31, 3));
      expect(month.average, closeTo(310 / 6, 0.001));
    });

    test('a period with no entries has no average, and a day after today does not count', () async {
      await drink(12, 90);
      final s = await app.sugarStats(FoodPeriod.week, today, today: today);
      expect((s.average, s.daysOver, s.daysIncomplete), (null, 0, 0));
    });
  });

  testWidgets('Stats: the sugar chart on Week, Day and Month', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
      }
    }

    await tester.runAsync(week);
    await tester.pumpWidget(ShadApp(home: FoodStats(app: app, now: today)));
    await settle();

    final card = find.ancestor(of: find.textContaining('Dashed line: Sugar Target'), matching: find.byType(AppCard));
    Finder inCard(Finder f) => find.descendant(of: card, matching: f);
    Finder bars(Color color) => inCard(find.byWidgetPredicate(
        (w) => w is Container && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).color == color));
    final line = inCard(find.byType(DashedLine));

    expect(inCard(find.text('Sugar, daily average')), findsOneWidget);
    expect(inCard(find.text('44 g', findRichText: true)), findsOneWidget);
    expect(tester.widget<Text>(find.text('2 days over the limit')).style?.color, AppColors.warningDeep);
    expect(find.text('Dashed line: Sugar Target (50 g). Amber bars are over it.'), findsOneWidget);
    expect(find.text('Sugar incomplete on 1 day.'), findsOneWidget);
    expect(bars(AppColors.warning), findsNWidgets(2)); // Tue and today
    expect(bars(AppColors.primaryBarSoft), findsNWidgets(2)); // Mon and Wed
    // The top of an amber bar is above the limit line; the 50 g bar ends at it.
    expect(tester.getTopLeft(bars(AppColors.warning).first).dy, lessThan(tester.getTopLeft(line).dy));
    expect(tester.getTopLeft(bars(AppColors.primaryBarSoft).last).dy, closeTo(tester.getTopLeft(line).dy, 0.01));

    await tester.tap(find.text('Month'));
    await settle();
    expect(inCard(find.text('Sugar, daily average')), findsOneWidget);
    expect(find.text('3 days over the limit'), findsOneWidget);
    expect(bars(AppColors.warning), findsNWidgets(3));

    await tester.tap(find.text('Day'));
    await settle();
    expect(inCard(find.text('Sugar')), findsOneWidget);
    expect(inCard(find.text('60 g', findRichText: true)), findsOneWidget);
    expect(find.text('Over the limit'), findsOneWidget);
    expect(bars(AppColors.warning), findsOneWidget);

    await tester.runAsync(() => app.settings.save(sugarTargetG: 80));
    await settle();
    expect(find.text('Over the limit'), findsNothing);
    expect(bars(AppColors.primary), findsOneWidget);
  });
}
