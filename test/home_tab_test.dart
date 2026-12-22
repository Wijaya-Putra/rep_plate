import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:rep_plate/screens/home_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 10, 9);
  @override
  DateTime now() => time;
}

const _profile = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
    activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5);

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump();
  }

  testWidgets('new user sees empty states', (tester) async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: _Clock());
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(_profile));
    await tester.pumpWidget(ShadApp(home: HomeBody(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Nothing logged yet'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Log your first meal'), findsOneWidget);
  });

  testWidgets('shows today, recent Workouts and the chart toggle', (tester) async {
    final clock = _Clock();
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      await app.saveProfile(_profile);
      final lunch = (await app.foodLog.mealSlots()).first.id;
      final rice = await app.nutrition.addFood('Rice', FoodSource.label,
          {Nutrient.energyKcal: 300, Nutrient.proteinG: 7});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 12), slot: lunch);
      final bench = (await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps)).id;
      final w = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(w, bench);
      await app.workoutLog.addSet(e, type: SetType.normal, weightKg: 80, reps: 5);
      clock.time = clock.time.add(const Duration(hours: 1));
      await app.workoutLog.finishWorkout(w, tickAll: true);
    });
    await tester.pumpWidget(ShadApp(home: HomeBody(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Thu 10 Dec'), findsOneWidget);
    expect(find.text('Eaten'), findsOneWidget);
    expect(find.text('+400'), findsOneWidget); // Calories Burnt
    expect(find.text('Protein'), findsOneWidget);
    expect(find.text('Volume this week'), findsOneWidget);
    expect(find.text('7/12'), findsOneWidget); // this week's Monday
    expect(find.text('19/10'), findsOneWidget); // 7 weeks earlier
    expect(find.textContaining('400 kg'), findsWidgets); // recent Workout volume
    expect(find.text('Last workout'), findsOneWidget);
  });

  final evening = DateTime(2026, 12, 10, 20);
  for (final (name, screen, on, off, burntOn, burntOff) in <(String, Widget Function(AppLayer), String, String, String, String)>[
    ('Home', (app) => HomeBody(app: app, now: evening), '1,800 kcal', '1,500 kcal', '+300', '300'),
    ('Food Diary', (app) => FoodDaily(app: app, now: evening), '1,800 kcal left', '1,500 kcal left',
        '500 eaten · 300 burnt', '500 eaten · 300 burnt'),
  ]) {
    testWidgets('$name: calories left follow the Calories Burnt switch at once', (tester) async {
      final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: _Clock());
      addTearDown(() => tester.runAsync(app.close));
      await tester.runAsync(() async {
        await app.saveProfile(_profile);
        await app.targets.override(Target.kcal, 2000);
        await app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: 500}, at: DateTime(2026, 12, 10, 12), slot: 0);
        final w = await app.workoutLog.startWorkout();
        await app.workoutLog.finishWorkout(w);
        await app.workoutLog.setCaloriesBurnt(w, 300);
      });
      await tester.pumpWidget(ShadApp(home: screen(app)));
      await settle(tester);
      expect(find.text(on, findRichText: true), findsOneWidget);
      expect(find.text(burntOn), findsOneWidget);

      await tester.runAsync(() => app.settings.save(addBurntToLeft: false));
      await settle(tester);
      expect(find.text(off, findRichText: true), findsOneWidget);
      expect(find.text(burntOff), findsOneWidget); // the Workout keeps its kcal
    });
  }

  testWidgets('Finish opens the Workout complete sheet; Save closes it', (tester) async {
    final clock = _Clock();
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    addTearDown(() => tester.runAsync(app.close));
    late int id;
    await tester.runAsync(() async {
      await app.saveProfile(_profile);
      id = await app.workoutLog.startWorkout();
      clock.time = clock.time.add(const Duration(hours: 1));
    });
    await tester.pumpWidget(ShadApp(home: WorkoutScreen(app: app, workoutId: id)));
    await settle(tester);
    await tester.tap(find.text('Finish'));
    await settle(tester);
    await settle(tester);
    expect(find.text('Workout complete'), findsOneWidget);
    expect(find.textContaining('Estimate from the MET'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, '222');
    await tester.tap(find.text('Save workout'));
    await settle(tester);
    expect(find.text('Workout complete'), findsNothing);
  });

  /// Home on 10 Dec with a Calorie Target of 2,000 after [log].
  Future<void> homeWith(WidgetTester tester, Future<void> Function(AppLayer app) log) async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: _Clock());
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      await app.saveProfile(_profile);
      await app.targets.override(Target.kcal, 2000);
      await log(app);
    });
    await tester.pumpWidget(ShadApp(home: HomeBody(app: app, now: evening)));
    await settle(tester);
  }

  testWidgets('macro cards show N/A when no entry has a value, not 0 g', (tester) async {
    await homeWith(tester, (app) =>
        app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: 500}, at: DateTime(2026, 12, 10, 12), slot: 0));
    expect(find.text('N/A'), findsNWidgets(3));
    expect(find.text('0 g'), findsNothing);
  });

  testWidgets('a macro card whose total leaves out N/A values says how many', (tester) async {
    await homeWith(tester, (app) async {
      final noon = DateTime(2026, 12, 10, 12);
      await app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: 500}, at: noon, slot: 0);
      await app.foodLog.quickAdd('Egg', {Nutrient.energyKcal: 70, Nutrient.proteinG: 60, Nutrient.fatG: 50}, at: noon, slot: 0);
      await app.foodLog.quickAdd('Oil', {Nutrient.energyKcal: 70, Nutrient.fatG: 20}, at: noon, slot: 0);
    });
    expect(find.text('60 g'), findsOneWidget);
    expect(find.text('2 N/A'), findsOneWidget); // protein
    expect(find.text('1 N/A'), findsOneWidget); // fat
    expect(find.text('N/A'), findsOneWidget); // carbs
    final cards = [for (var i = 0; i < 3; i++) tester.getRect(find.byType(AppStatCard).at(i))];
    expect(cards.map((r) => (r.top, r.bottom)).toSet(), hasLength(1));
  });

  testWidgets('a day over the Calorie Target says how much it is over', (tester) async {
    await homeWith(tester, (app) =>
        app.foodLog.quickAdd('Feast', {Nutrient.energyKcal: 13628}, at: DateTime(2026, 12, 10, 12), slot: 0));
    expect(find.text('CALORIES OVER'), findsOneWidget);
    expect(find.text('CALORIES LEFT'), findsNothing);
    expect(find.text('11,628 kcal', findRichText: true), findsOneWidget);
  });

  testWidgets('with large text the week labels stay on one line and the bars share one baseline', (t) async {
    t.view.physicalSize = const Size(411, 2400);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final clock = _Clock();
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    addTearDown(() => t.runAsync(app.close));
    await t.runAsync(() async {
      await app.saveProfile(_profile);
      final w = await app.workoutLog.startWorkout();
      clock.time = clock.time.add(const Duration(hours: 1));
      await app.workoutLog.finishWorkout(w);
    });
    await t.pumpWidget(ShadApp(home: HomeBody(app: app, now: DateTime(2027, 1, 28))));
    await settle(t);
    final week = find.text('25/1');
    expect(week, findsOneWidget);
    expect(t.renderObject<RenderParagraph>(find.descendant(of: week, matching: find.byType(RichText))).size.height, lessThan(20));
    final bars = find.byWidgetPredicate((w) => w is FractionallySizedBox && w.widthFactor == 0.62);
    expect(bars, findsNWidgets(8));
    expect({for (var i = 0; i < 8; i++) t.getRect(bars.at(i)).bottom}, hasLength(1));
  });
}
