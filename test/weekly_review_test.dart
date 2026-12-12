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

  test('defaults are week start Monday, review Sunday 19:00; the next review is scheduled', () async {
    final s = await app.weeklyReview.settings();
    expect((s.weekStartDay, s.reviewDay, s.hour, s.minute), (DateTime.monday, DateTime.sunday, 19, 0));
    clock.time = DateTime(2026, 12, 10, 8);
    await app.weeklyReview.saveSettings(s);
    expect(notifier.scheduled, DateTime(2026, 12, 13, 19));
    await app.weeklyReview.saveSettings(ReviewSettings(
        weekStartDay: DateTime.monday, reviewDay: DateTime.friday, hour: 8, minute: 30));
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
    await app.weeklyReview.saveSettings(ReviewSettings(
        weekStartDay: DateTime.wednesday, reviewDay: DateTime.tuesday, hour: 20, minute: 0));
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
}
