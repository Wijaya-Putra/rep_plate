import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/exercise_detail_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/history_screens.dart';
import 'package:rep_plate/screens/profile_shortcuts.dart';
import 'package:rep_plate/screens/weekly_review_screen.dart';
import 'package:rep_plate/screens/weight_screen.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 13, 19); // a Sunday
  @override
  DateTime now() => time;
}

/// Each kind of value has one format on every screen (#128).
void main() {
  late AppLayer app;
  late _Clock clock;
  setUp(() {
    clock = _Clock();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
  });
  tearDown(() => app.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> show(WidgetTester t, Widget page) async {
    t.view.physicalSize = const Size(800, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: page, builder: appBuilder));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await settle(t);
  }

  /// A one-hour Workout on 8 Dec with one Set of [kg] × [reps]; finished unless [running].
  Future<(int, int)> workout(WidgetTester t, double kg, int reps, {bool running = false}) async {
    late (int, int) ids;
    await t.runAsync(() async {
      final bench = await app.training.createExercise(name: 'Bench Test', type: ExerciseType.weightReps);
      clock.time = DateTime(2026, 12, 8, 18);
      final w = await app.workoutLog.startWorkout();
      final set = await app.workoutLog.addSet(await app.workoutLog.addExercise(w, bench.id), weightKg: kg, reps: reps);
      if (running) {
        await app.workoutLog.tickSet(set);
      } else {
        clock.time = DateTime(2026, 12, 8, 19);
        await app.workoutLog.finishWorkout(w, tickAll: true);
      }
      clock.time = DateTime(2026, 12, 13, 19);
      ids = (w, bench.id);
    });
    return ids;
  }

  Future<void> profile(WidgetTester t) => t.runAsync(() => app.saveProfile(const Profile(
      sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80, activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5)));

  testWidgets('Weekly Review has thousands separators and its days', (t) async {
    await profile(t);
    await workout(t, 125, 10);
    await t.runAsync(() async {
      final feast = await app.nutrition.addFood('Feast', FoodSource.label, {Nutrient.energyKcal: 2600});
      await app.foodLog.log(feast, grams: 100, at: DateTime(2026, 12, 8, 12), slot: 0);
    });
    await show(t, WeeklyReviewScreen(app: app));
    expect(find.text('Mon 7 – Sun 13 Dec'), findsOneWidget);
    expect(find.text('Volume: 1,250 kg'), findsOneWidget);
    expect(find.text('2,600 kcal'), findsOneWidget);
    expect(find.text('avg per day · target 2,209'), findsOneWidget);
  });

  testWidgets('Volume of the active Workout has a thousands separator', (t) async {
    final (w, _) = await workout(t, 125, 10, running: true);
    await show(t, WorkoutScreen(app: app, workoutId: w));
    expect(find.text('1,250 kg'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a lifted weight shows in full in Statistics, the Exercise and the history', (t) async {
    final (w, bench) = await workout(t, 81.25, 5);
    await show(t, StatisticsPage(app: app));
    expect(find.text('81.25 kg × 5'), findsOneWidget);
    final exercise = (await t.runAsync(() => app.training.exercises(query: 'Bench Test')))!.singleWhere((e) => e.id == bench);
    await t.pumpWidget(const SizedBox());
    await show(t, ExerciseDetailScreen(app: app, exercise: exercise));
    expect(find.textContaining('81.25'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await show(t, WorkoutDetailScreen(app: app, workoutId: w));
    expect(find.text('81.25×5'), findsOneWidget);
  });

  testWidgets('a lifted weight of 1000 kg or more has a separator and keeps its decimals', (t) async {
    final (w, _) = await workout(t, 1250.5, 1);
    await show(t, WorkoutDetailScreen(app: app, workoutId: w));
    expect(find.text('1,250.5×1'), findsOneWidget);
  });

  testWidgets('a typed body weight shows in full; its trend keeps one decimal', (t) async {
    await profile(t);
    await t.runAsync(() => app.review.logWeight(81.25, date: DateTime(2026, 12, 12)));
    await t.runAsync(() => app.review.logWeight(80, date: DateTime(2026, 12, 13)));
    await show(t, WeightScreen(app: app));
    expect(find.text('80.6 kg', findRichText: true), findsOneWidget);
    expect(find.text('81.25 kg'), findsOneWidget);
    expect(find.text('80 kg'), findsNWidgets(2)); // Latest, and its row
    await t.pumpWidget(const SizedBox());
    await show(t, ProfileTab(app: app));
    expect(find.textContaining('80 kg now'), findsOneWidget);
  });

  testWidgets('an old entry shows a full date and a 24-hour time', (t) async {
    late FoodLogEntry entry;
    await t.runAsync(() async {
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 150, at: DateTime(2026, 12, 10, 19, 5), slot: 1);
      entry = (await app.foodLog.entries(DateTime(2026, 12, 10))).single;
    });
    await show(t, EntryScreen(app: app, foodName: 'Rice', entry: entry, now: DateTime(2026, 12, 13, 20)));
    expect(find.text('Logged 10 Dec 2026 at 19:05 · 200 kcal per 100 g'), findsOneWidget);
    expect(find.text('10 Dec 2026'), findsOneWidget);
  });

  testWidgets('Calories Burnt in Edit workout accepts a comma and shows the exact plain number', (t) async {
    final (w, _) = await workout(t, 80, 5);
    await show(t, EditWorkoutScreen(app: app, workoutId: w));
    await t.enterText(find.byType(EditableText).last, '1312,5');
    await tap(t, find.text('Save'));
    expect((await t.runAsync(() => app.workoutLog.workout(w)))!.caloriesBurntOverride, 1312.5);

    await t.pumpWidget(const SizedBox());
    await show(t, EditWorkoutScreen(app: app, workoutId: w));
    expect(find.text('1312.5'), findsOneWidget);
  });

  testWidgets('Calories Burnt of a finished Workout accepts a comma', (t) async {
    final (w, _) = await workout(t, 80, 5);
    await show(t, WorkoutCompleteSheet(app: app, workoutId: w));
    await t.enterText(find.byType(EditableText).last, '312,5');
    await tap(t, find.text('Save workout'));
    expect((await t.runAsync(() => app.workoutLog.workout(w)))!.caloriesBurntOverride, 312.5);
  });
}
