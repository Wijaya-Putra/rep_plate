import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 9, 8);
  @override
  DateTime now() => time;
}

const profile = Profile(sex: Sex.female, ageYears: 25, heightCm: 165, weightKg: 60.5,
    activity: ActivityLevel.active, goal: Goal.gain, rateKgPerWeek: 0.25);

/// Two days of every kind of data: 9 Dec (old) and 20 Dec (new).
Future<AppLayer> filled() async {
  final clock = _Clock();
  final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
  await app.saveProfile(profile);
  await app.review.logWeight(61, date: DateTime(2026, 12, 9));
  await app.review.logWeight(60, date: DateTime(2026, 12, 20));
  final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
  await app.nutrition.addServing(rice, 'bowl', 150, weighed: true);
  final slot = (await app.foodLog.mealSlots()).first;
  await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 9, 12), slot: slot.id);
  await app.foodLog.log(rice, grams: 200, at: DateTime(2026, 12, 20, 23, 30), slot: slot.id);
  await app.savedMeals.create('Lunch', [(rice.id, 100.0)]);
  final squat = (await app.training.exercises()).first.id;
  for (final day in [DateTime(2026, 12, 9, 8), DateTime(2026, 12, 20, 8)]) {
    clock.time = day;
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, squat);
    await app.workoutLog.addSet(e, weightKg: 60, reps: 5);
    await app.workoutLog.finishWorkout(w, tickAll: true);
  }
  final push = await app.routines.create('Push');
  await app.routines.addExercise(push, squat);
  return app;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  setUp(() async => app = await filled());
  tearDown(() => app.close());

  Future<int> count(String table) async =>
      (await app.backup.export()).split('"$table":[')[1].split(']')[0].split('},{').where((s) => s.isNotEmpty).length;

  Future<void> expectKept({bool food = true, bool workouts = true, bool weight = true, bool routines = true, bool mine = true}) async {
    expect((await app.foodLog.entries(DateTime(2026, 12, 20))).length, food ? 1 : 0);
    expect((await app.workoutLog.pastWorkouts()).length, workouts ? 2 : 0);
    expect((await app.review.weightEntries()).length, weight ? 2 : 0);
    expect((await app.routines.all()).length, routines ? 1 : 0);
    expect((await app.nutrition.foods()).length, mine ? 1 : 0);
    expect((await app.savedMeals.all()).length, mine ? 1 : 0);
    expect(await app.profile(), profile);
    expect((await app.foodLog.mealSlots()).length, 4);
  }

  test('food entries only: Foods, Workouts and the rest stay', () async {
    await app.dataDeletion.delete({DeleteCategory.foodEntries});
    expect((await app.foodLog.entries(DateTime(2026, 12, 9))), isEmpty);
    expect((await app.foodLog.entries(DateTime(2026, 12, 20))), isEmpty);
    expect(await count('entry_servings'), 0);
    expect((await app.nutrition.foods()).length, 1);
    expect((await app.workoutLog.pastWorkouts()).length, 2);
    expect((await app.review.weightEntries()).length, 2);
    expect((await app.routines.all()).length, 1);
    expect((await app.savedMeals.all()).length, 1);
  });

  test('workouts only: Exercises, Workout Exercises and Sets go, other data stays', () async {
    await app.dataDeletion.delete({DeleteCategory.workouts});
    expect(await app.workoutLog.pastWorkouts(), isEmpty);
    expect(await count('workout_exercises'), 0);
    expect(await count('workout_sets'), 0);
    expect((await app.training.exercises()), isNotEmpty);
    await expectKept(workouts: false);
  });

  test('weight entries only', () async {
    await app.dataDeletion.delete({DeleteCategory.weightEntries});
    await expectKept(weight: false);
  });

  test('routines only', () async {
    await app.dataDeletion.delete({DeleteCategory.routines});
    expect(await count('routine_exercises'), 0);
    await expectKept(routines: false);
  });

  test('my foods and Saved Meals: entries stay with their name and lose the Food link', () async {
    await app.dataDeletion.delete({DeleteCategory.foodsAndMeals});
    expect(await count('servings'), 0);
    expect(await count('saved_meal_items'), 0);
    final entry = (await app.foodLog.entries(DateTime(2026, 12, 20))).single;
    expect((entry.foodName, entry.grams), ('Nasi', 200));
    await expectKept(mine: false);
  });

  test('a date range deletes only inside it, whole days, ends included', () async {
    await app.dataDeletion.delete({DeleteCategory.foodEntries, DeleteCategory.workouts, DeleteCategory.weightEntries},
        range: (from: DateTime(2026, 12, 20), to: DateTime(2026, 12, 20)));
    expect((await app.foodLog.entries(DateTime(2026, 12, 20))), isEmpty);
    expect((await app.foodLog.entries(DateTime(2026, 12, 9))).length, 1);
    expect((await app.workoutLog.pastWorkouts()).single.startedAt, DateTime(2026, 12, 9, 8));
    expect((await app.review.weightEntries()).single.kg, 61);
    expect(await count('workout_sets'), 1);
  });

  test('a date range does not touch categories without dates', () async {
    await app.dataDeletion.delete({DeleteCategory.routines, DeleteCategory.foodsAndMeals},
        range: (from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 2)));
    expect((await app.routines.all()), isEmpty);
    expect((await app.nutrition.foods()), isEmpty);
  });

  test('delete everything keeps the profile and Meal Slots, and notifies', () async {
    var notified = 0;
    app.addListener(() => notified++);
    await app.dataDeletion.deleteAll();
    expect(notified, 1);
    await expectKept(food: false, workouts: false, weight: false, routines: false, mine: false);
    expect(await count('food_log_entries'), 0);
  });

  test('nothing selected changes nothing', () async {
    await app.dataDeletion.delete({});
    await expectKept();
  });

  test('deleting the active Workout stops the rest timer', () async {
    final w = await app.workoutLog.startWorkout();
    final set = await app.workoutLog.addSet(
        await app.workoutLog.addExercise(w, (await app.training.exercises()).first.id), weightKg: 50, reps: 5);
    await app.workoutLog.tickSet(set);
    expect(app.restTimer.remaining, isNotNull);
    await app.dataDeletion.delete({DeleteCategory.workouts});
    expect(app.restTimer.remaining, isNull);
  });

  test('a range with from after to is rejected', () async {
    expect(() => app.dataDeletion.delete({DeleteCategory.foodEntries}, range: (from: DateTime(2026, 12, 20), to: DateTime(2026, 12, 9))),
        throwsArgumentError);
    expect((await app.foodLog.entries(DateTime(2026, 12, 9))).length, 1);
  });

  test('count says how many records a delete removes, with and without a range', () async {
    expect(await app.dataDeletion.count(DeleteCategory.values.toSet()), {
      DeleteCategory.foodEntries: 2,
      DeleteCategory.workouts: 2,
      DeleteCategory.weightEntries: 2,
      DeleteCategory.routines: 1,
      DeleteCategory.foodsAndMeals: 2,
    });
    expect(
        await app.dataDeletion.count({DeleteCategory.foodEntries, DeleteCategory.routines},
            range: (from: DateTime(2026, 12, 20), to: DateTime(2026, 12, 20))),
        {DeleteCategory.foodEntries: 1, DeleteCategory.routines: 1});
    await expectKept();
  });
}
