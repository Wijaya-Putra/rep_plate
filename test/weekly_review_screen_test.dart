import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/weekly_review_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 13, 19); // a Sunday
  @override
  DateTime now() => time;
}

/// The Weekly Review in the groups of its board (#132).
void main() {
  late AppLayer app;
  late _Clock clock;
  setUp(() {
    clock = _Clock();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
  });
  tearDown(() => app.close());

  Future<void> show(WidgetTester t, {Size size = const Size(390, 1800), double textScale = 1}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(ShadApp(key: UniqueKey(), theme: appTheme(), home: WeeklyReviewScreen(app: app), builder: appBuilder));
    for (var i = 0; i < 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> eat(int day, int hour, double kcal, {double? protein}) => app.foodLog.quickAdd(
      'Meal', {Nutrient.energyKcal: kcal, Nutrient.proteinG: ?protein},
      at: DateTime(2026, 12, day, hour), slot: 0);

  Future<void> fullWeek() async {
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
    await eat(7, 12, 1000, protein: 120);
    await eat(7, 21, 800, protein: 40);
    await eat(8, 11, 9000, protein: 140); // over
    final bench = await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps);
    for (final (day, kg) in [(8, 80.0), (10, 85.0)]) {
      clock.time = DateTime(2026, 12, day, 18);
      final w = await app.workoutLog.startWorkout();
      await app.workoutLog.addSet(await app.workoutLog.addExercise(w, bench.id), weightKg: kg, reps: 10);
      clock.time = DateTime(2026, 12, day, 19, 2, 3);
      await app.workoutLog.finishWorkout(w, tickAll: true);
    }
    clock.time = DateTime(2026, 12, 13, 19);
    await app.review.logWeight(79, date: DateTime(2026, 12, 1));
    await app.review.logWeight(78.5, date: DateTime(2026, 12, 12));
    await app.foodLog.skip(DateTime(2026, 12, 9), 0);
  }

  void expectTexts(List<String> texts) {
    for (final s in texts) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
  }

  testWidgets('shows the groups of the board with every number of the week', (t) async {
    await t.runAsync(() async {
      await fullWeek();
      await app.settings.save(eatingWindowOn: true);
    });
    await show(t);
    expectTexts([
      'Mon 7 – Sun 13 Dec',
      'Eating', '5,400 kcal', 'avg per day · target 2,209', 'Average protein: 150 g', 'High-accuracy energy: 0 %',
      'Days on target', '1 of 2',
      'Training', '2 Workouts', '2:04:06 · 1 PR', 'Volume: 1,650 kg',
      'Weight', '−0.5 kg', '79.0 → 78.5',
      'Skipped and fasting', 'Skipped: 1 · Breakfast × 1', 'Average fast: 14:00 per day',
      'Review day', 'Review time', //
    ]);
  });

  testWidgets('the average fast hides when the Eating Window is off', (t) async {
    await t.runAsync(fullWeek);
    await show(t);
    expect(find.text('Skipped and fasting'), findsOneWidget);
    expect(find.textContaining('Average fast'), findsNothing);
  });

  testWidgets('an empty week without a Calorie Target shows N/A for each missing value', (t) async {
    await t.runAsync(() => app.settings.save(eatingWindowOn: true));
    await show(t);
    expect(find.text('N/A'), findsNWidgets(3)); // Eating, Days on target, Weight
    expectTexts([
      'avg per day', 'Average protein: N/A', 'High-accuracy energy: N/A', //
      '0 Workouts', '0:00:00 · 0 PRs', 'Volume: 0 kg', 'Skipped: 0', 'Average fast: N/A',
    ]);
  });

  testWidgets('one Weight Entry shows the side of the trend that is missing as N/A', (t) async {
    await t.runAsync(() => app.review.logWeight(78.5, date: DateTime(2026, 12, 12)));
    await show(t);
    expect(find.text('N/A → 78.5'), findsOneWidget);
  });

  testWidgets('a week over two months names both', (t) async {
    clock.time = DateTime(2026, 12, 6, 19);
    await show(t);
    expect(find.text('Mon 30 Nov – Sun 6 Dec'), findsOneWidget);
  });

  testWidgets('nothing overflows on a narrow phone with large text', (t) async {
    await t.runAsync(() async {
      await fullWeek();
      await app.settings.save(eatingWindowOn: true);
    });
    for (final scale in [1.0, 1.3, 2.0, 3.0]) {
      await show(t, size: const Size(320, 4000), textScale: scale);
      expect(t.takeException(), isNull, reason: 'x$scale');
      expect(find.text('5,400 kcal'), findsOneWidget);
    }
  });
}
