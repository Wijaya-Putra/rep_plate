import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/profile_shortcuts.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 7, 18);
  @override
  DateTime now() => time;
}

void main() {
  late AppLayer app;
  final clock = _Clock();
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock));
  tearDown(() => app.close());

  Future<void> show(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ShadApp(home: page));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
  }

  Future<void> bench(List<(SetType, double, int)> sets) async {
    final ex = await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps);
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, ex.id);
    for (final (t, kg, reps) in sets) {
      await app.workoutLog.addSet(e, type: t, weightKg: kg, reps: reps);
    }
    clock.time = clock.time.add(const Duration(hours: 1));
    await app.workoutLog.finishWorkout(w, tickAll: true);
  }

  testWidgets('Statistics shows Volume and Personal Records without Warm-up Sets', (tester) async {
    await tester.runAsync(() => bench([(SetType.warmUp, 190, 1), (SetType.normal, 80, 5)]));
    await show(tester, StatisticsPage(app: app));
    expect(find.text('Bench'), findsOneWidget);
    expect(find.textContaining('80 kg'), findsWidgets);
    expect(find.textContaining('190'), findsNothing);
    expect(find.text('200'), findsOneWidget); // y-axis tick for a 400 kg top bar
    expect(find.textContaining('Volume'), findsWidgets);
  });

  testWidgets('Calendar marks days with a Workout (not food-only days) and shows a tapped day', (tester) async {
    await tester.runAsync(() async {
      clock.time = DateTime(2026, 12, 7, 18);
      await bench([(SetType.normal, 80, 5)]);
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      final slot = (await app.foodLog.mealSlots()).first.id;
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 8), slot: slot);
    });
    await show(tester, CalendarPage(app: app, initialMonth: DateTime(2026, 12)));
    expect(find.byKey(const ValueKey('mark-2026-12-07')), findsOneWidget);
    expect(find.byKey(const ValueKey('mark-2026-12-10')), findsNothing); // food only
    expect(find.byKey(const ValueKey('mark-2026-12-08')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('day-2026-12-10')));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    expect(find.textContaining('200 kcal'), findsOneWidget);
  });

  final bars = find.byWidgetPredicate((w) =>
      w is Container && w.decoration is BoxDecoration &&
      (w.decoration! as BoxDecoration).borderRadius == const BorderRadius.vertical(top: Radius.circular(3)));

  testWidgets('Statistics with one Workout says "Last workout" and has a narrow bar', (tester) async {
    await tester.runAsync(() => bench([(SetType.normal, 80, 5)]));
    await show(tester, StatisticsPage(app: app));
    expect(find.text('Last workout · warm-up sets left out'), findsOneWidget);
    expect(tester.getSize(bars).width, inInclusiveRange(10, 40));

    await tester.runAsync(() => bench([(SetType.normal, 80, 5)]));
    await show(tester, StatisticsPage(key: UniqueKey(), app: app));
    expect(find.text('Last 2 workouts · warm-up sets left out'), findsOneWidget);
  });

  testWidgets('Statistics leaves out an Exercise without a record; a timed one shows its best time', (tester) async {
    await tester.runAsync(() async {
      final w = await app.workoutLog.startWorkout();
      for (final (name, type, seconds, kg, km) in [
        ('Plank', ExerciseType.duration, null, null, null),
        ('Side plank', ExerciseType.duration, 90, null, null),
        ('Carry', ExerciseType.weightDistance, null, 40.0, 0.1),
      ]) {
        final e = await app.training.createExercise(name: name, type: type);
        await app.workoutLog.addSet(await app.workoutLog.addExercise(w, e.id),
            durationSeconds: seconds, weightKg: kg, distanceKm: km);
      }
      await app.workoutLog.finishWorkout(w, tickAll: true);
    });
    await show(tester, StatisticsPage(app: app));
    expect(find.text('Plank'), findsNothing);
    expect(find.text('0 reps'), findsNothing);
    expect(find.text('1:30'), findsOneWidget);
    expect(find.text('40 kg'), findsOneWidget);
  });

  testWidgets('Statistics without any record says so', (tester) async {
    await tester.runAsync(() => bench([]));
    await show(tester, StatisticsPage(app: app));
    expect(find.text('No records yet'), findsOneWidget);
  });

  testWidgets('Calendar shows N/A for food without values, and how many a total leaves out', (tester) async {
    await tester.runAsync(() async {
      clock.time = DateTime(2026, 12, 7, 18);
      await bench([(SetType.normal, 80, 5)]);
      await app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: 500}, at: DateTime(2026, 12, 7, 12), slot: 0);
    });
    final now = DateTime(2026, 12, 7);
    await show(tester, CalendarPage(app: app, now: now));
    expect(find.text('500 kcal · P N/A · C N/A · F N/A'), findsOneWidget);

    await tester.runAsync(() => app.foodLog.quickAdd('Egg', {Nutrient.energyKcal: 70, Nutrient.proteinG: 6},
        at: DateTime(2026, 12, 7, 13), slot: 0));
    await show(tester, CalendarPage(key: UniqueKey(), app: app, now: now));
    expect(find.text('570 kcal · P 6 (1 N/A) · C N/A · F N/A'), findsOneWidget);
  });
}
