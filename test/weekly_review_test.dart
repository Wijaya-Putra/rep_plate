import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class FakeClock implements Clock {
  FakeClock(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

class FakeReviewNotifier implements ReviewNotifier {
  DateTime? scheduled;
  @override
  Future<void> schedule(DateTime at) async => scheduled = at;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // 2026-12-13 is a Sunday.
  late FakeClock clock;
  late FakeReviewNotifier notifier;
  late AppLayer app;

  setUp(() async {
    clock = FakeClock(DateTime(2026, 12, 13, 19));
    notifier = FakeReviewNotifier();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock, reviewNotifier: notifier);
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
  });
  tearDown(() => app.close());

  Future<void> eat(String name, FoodSource source, Nutrients per100g, double grams, DateTime at) async {
    final food = await app.nutrition.addFood(name, source, per100g);
    await app.foodLog.log(food, grams: grams, at: at, slot: 0);
  }

  Future<void> train(DateTime at, double kg, int reps) async {
    clock.time = at;
    final w = await app.workoutLog.startWorkout();
    final ex = await app.training.createExercise(name: 'Bench $at', type: ExerciseType.weightReps);
    await app.workoutLog.addSet(await app.workoutLog.addExercise(w, ex.id), weightKg: kg, reps: reps);
    clock.time = at.add(const Duration(hours: 1));
    await app.workoutLog.finishWorkout(w, tickAll: true);
  }

  test('defaults are review Sunday 19:00; the next review is scheduled', () async {
    final s = await app.weeklyReview.settings();
    expect((s.reviewDay, s.hour, s.minute), (DateTime.sunday, 19, 0));
    clock.time = DateTime(2026, 12, 10, 8);
    await app.weeklyReview.saveSettings(s);
    expect(notifier.scheduled, DateTime(2026, 12, 13, 19));
    await app.weeklyReview.saveSettings(ReviewSettings(
        reviewDay: DateTime.friday, hour: 8, minute: 30));
    expect(notifier.scheduled, DateTime(2026, 12, 11, 8, 30));
  });

  test('the review shows every number of the week and leaves out other weeks', () async {
    await train(DateTime(2026, 12, 8, 10), 80, 5); // Tuesday: in the week
    await train(DateTime(2026, 12, 9, 10), 60, 10); // Wednesday
    await train(DateTime(2026, 12, 6, 10), 100, 10); // previous Sunday: out
    clock.time = DateTime(2026, 12, 13, 19);

    // Monday 260 kcal High; Tuesday 300 kcal Medium with no protein or iron value.
    await eat('Rice', FoodSource.label, {Nutrient.energyKcal: 130, Nutrient.proteinG: 2.7, Nutrient.ironMg: 1}, 200,
        DateTime(2026, 12, 7, 12));
    await eat('Snack', FoodSource.estimate, {Nutrient.energyKcal: 300}, 100, DateTime(2026, 12, 8, 12));
    await eat('Out', FoodSource.label, {Nutrient.energyKcal: 999}, 100, DateTime(2026, 12, 6, 12));

    await app.review.logWeight(82.0, date: DateTime(2026, 12, 6));
    await app.review.logWeight(81.0, date: DateTime(2026, 12, 8));
    await app.review.logWeight(80.0, date: DateTime(2026, 12, 13));

    final r = await app.weeklyReview.current();
    expect(r.start, DateTime(2026, 12, 7));
    expect(r.workouts, 2);
    expect(r.volumeKg, 80 * 5 + 60 * 10);
    expect(r.loggedDays, 2);
    expect(r.avgKcal, 280);
    expect(r.calorieTarget, (await app.targets.today())!.kcal);
    expect(r.avgProteinG, closeTo(5.4, 1e-9)); // Tuesday has no protein value: not averaged
    expect(r.averages[Nutrient.ironMg], closeTo(2, 1e-9));
    expect(r.highAccuracyShare, closeTo(260 / 560, 1e-9));
    expect(r.trendChangeKg, closeTo(80.5 - 82.0, 1e-9));
  });

  test('week boundaries follow the settings', () async {
    await app.settings.save(weekStartDay: DateTime.wednesday);
    await app.weeklyReview.saveSettings(ReviewSettings(
        reviewDay: DateTime.tuesday, hour: 20, minute: 0));
    clock.time = DateTime(2026, 12, 15, 20); // Tuesday review time
    await eat('A', FoodSource.label, {Nutrient.energyKcal: 100}, 100, DateTime(2026, 12, 9, 12)); // Wed: in
    await eat('B', FoodSource.label, {Nutrient.energyKcal: 500}, 100, DateTime(2026, 12, 8, 12)); // Tue before: out
    final r = await app.weeklyReview.current();
    expect(r.start, DateTime(2026, 12, 9));
    expect(r.avgKcal, 100);
  });

  test('an empty week has no averages and no trend change', () async {
    final r = await app.weeklyReview.current();
    expect((r.workouts, r.volumeKg, r.loggedDays), (0, 0, 0));
    expect((r.avgKcal, r.avgProteinG, r.highAccuracyShare, r.trendChangeKg), (null, null, null, null));
  });

  group('days on target', () {
    Future<void> quick(DateTime at, double? kcal) =>
        app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: ?kcal}, at: at, slot: 0);

    test('counts like the monthly Food Stats, with the Calories Burnt switch on and off', () async {
      final target = (await app.calorieTarget())!.toDouble();
      await quick(DateTime(2026, 12, 7, 12), target); // exactly 0 kcal left: on target
      await quick(DateTime(2026, 12, 8, 12), target + 1); // over
      await quick(DateTime(2026, 12, 9, 12), target + 300); // over, but the Workout below covers it
      await quick(DateTime(2026, 12, 10, 12), 100);
      final w = await app.workoutLog.startWorkout();
      await app.workoutLog.finishWorkout(w);
      await app.workoutLog.editWorkout(w, startedAt: DateTime(2026, 12, 9, 18), duration: const Duration(hours: 1));
      await app.workoutLog.setCaloriesBurnt(w, 300);

      Future<int?> month() async => (await app.foodMonth(DateTime(2026, 12), today: clock.time)).underTarget;
      final on = await app.weeklyReview.current();
      expect((on.daysOnTarget, on.loggedDays, await month()), (3, 4, 3));
      await app.settings.save(addBurntToLeft: false);
      expect(((await app.weeklyReview.current()).daysOnTarget, await month()), (2, 2));
    });

    test('is N/A without a Calorie Target', () async {
      final fresh = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
      await fresh.foodLog.quickAdd('Meal', {Nutrient.energyKcal: 500}, at: DateTime(2026, 12, 7, 12), slot: 0);
      final r = await fresh.weeklyReview.current();
      expect((r.daysOnTarget, r.loggedDays), (null, 1));
      await fresh.close();
    });
  });

  test('training time and Personal Records follow the Workout history', () async {
    final bench = await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps);
    Future<void> bench1(DateTime at, double kg, Duration time) async {
      clock.time = at;
      final w = await app.workoutLog.startWorkout();
      await app.workoutLog.addSet(await app.workoutLog.addExercise(w, bench.id), weightKg: kg, reps: 5);
      clock.time = at.add(time);
      await app.workoutLog.finishWorkout(w, tickAll: true);
    }

    await bench1(DateTime(2026, 12, 6, 10), 80, const Duration(hours: 3)); // the week before: out
    await bench1(DateTime(2026, 12, 8, 10), 85, const Duration(hours: 1, minutes: 20, seconds: 5)); // a record
    await bench1(DateTime(2026, 12, 10, 10), 82, const Duration(hours: 1, minutes: 9)); // none
    await bench1(DateTime(2026, 12, 12, 10), 90, const Duration(minutes: 5)); // a record
    clock.time = DateTime(2026, 12, 13, 19);
    final r = await app.weeklyReview.current();
    expect((r.workouts, r.personalRecords), (3, 2));
    expect(r.trainingTime, const Duration(hours: 2, minutes: 34, seconds: 5));
  });

  test('the weight trend has a start and an end; a missing side is null', () async {
    Future<(double?, double?, double?)> trend() async {
      final r = await app.weeklyReview.current();
      return (r.trendStartKg, r.trendEndKg, r.trendChangeKg);
    }

    expect(await trend(), (null, null, null));
    final id = await app.review.logWeight(80, date: DateTime(2026, 12, 10));
    expect(await trend(), (null, 80, null));
    await app.review.logWeight(82, date: DateTime(2026, 12, 1));
    expect(await trend(), (82, 80, -2));
    await app.review.deleteWeight(id);
    expect(await trend(), (82, null, null));
  });

  group('average fast', () {
    Future<void> snack(int day, int hour, [int minute = 0]) =>
        app.foodLog.quickAdd('Meal', {Nutrient.energyKcal: 100}, at: DateTime(2026, 12, day, hour, minute), slot: 0);
    Future<Duration?> fast() async => (await app.weeklyReview.current()).averageFast;

    test('is the mean from the last entry of a day to the first of the next, inside the week', () async {
      await snack(6, 12); // the Sunday before: out
      await snack(7, 8);
      await snack(7, 22);
      await snack(8, 12); // 14:00
      await snack(8, 21);
      await snack(9, 11, 10); // 14:10
      await snack(11, 9); // the 10th has no entry: no pair on either side
      expect(await fast(), const Duration(hours: 14, minutes: 5));
    });

    test('is null when no two days in a row have entries', () async {
      expect(await fast(), null);
      await snack(7, 20);
      await snack(9, 8);
      expect(await fast(), null);
    });
  });
}
