import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/home_screen.dart';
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
    expect(find.textContaining('0 kcal eaten'), findsOneWidget);
    expect(find.textContaining('0 kcal burnt'), findsOneWidget);
    expect(find.text('No workouts yet'), findsOneWidget);
    expect(find.textContaining('Finish one to see the chart'), findsOneWidget);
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
      await app.workoutLog.finishWorkout(w);
    });
    await tester.pumpWidget(ShadApp(home: HomeBody(app: app, now: DateTime(2026, 12, 10))));
    await settle(tester);

    expect(find.textContaining('300 kcal eaten'), findsOneWidget);
    expect(find.textContaining('400 kcal burnt'), findsOneWidget);
    expect(find.textContaining('Protein 7 /'), findsOneWidget);
    expect(find.text('Duration per week (min)'), findsOneWidget);
    expect(find.text('7/12'), findsOneWidget); // this week's Monday
    expect(find.text('19/10'), findsOneWidget); // 7 weeks earlier
    expect(find.textContaining('400 kg'), findsOneWidget); // recent Workout volume
    await tester.tap(find.text('Volume'));
    await tester.pump();
    expect(find.text('Volume per week (kg)'), findsOneWidget);
    await tester.tap(find.text('Reps'));
    await tester.pump();
    expect(find.text('Reps per week'), findsOneWidget);
  });
}
