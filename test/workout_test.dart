import 'dart:io';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<int> exerciseId(AppLayer app, String name) async =>
      (await app.training.exercises(query: name)).firstWhere((e) => e.name == name).id;

  test('a Workout in progress, with its Exercises and Sets, survives the app being closed', () async {
    final dir = await Directory.systemTemp.createTemp('rep_plate');
    final file = File('${dir.path}/db.sqlite');
    final clock = FakeClock(DateTime(2026, 12, 10, 18));

    final first = AppLayer(AppDatabase(NativeDatabase(file)), clock: clock);
    final workout = await first.workoutLog.startWorkout();
    final bench = await first.workoutLog
        .addExercise(workout, await exerciseId(first, 'Barbell Bench Press - Medium Grip'));
    final warmUp = await first.workoutLog.addSet(bench, type: SetType.warmUp, weightKg: 40, reps: 10);
    await first.workoutLog.addSet(bench, weightKg: 80, reps: 5);
    await first.workoutLog.tickSet(warmUp);
    await first.close();

    final second = AppLayer(AppDatabase(NativeDatabase(file)), clock: clock);
    final active = (await second.workoutLog.activeWorkout())!;
    expect(active.startedAt, DateTime(2026, 12, 10, 18));
    expect(active.duration, isNull);
    final logged = active.exercises.single;
    expect(logged.exercise.name, 'Barbell Bench Press - Medium Grip');
    expect([for (final s in logged.sets) (s.type, s.weightKg, s.reps, s.done)], [
      (SetType.warmUp, 40.0, 10, true),
      (SetType.normal, 80.0, 5, false),
    ]);
    await second.close();
    await dir.delete(recursive: true);
  });

  test('each Exercise Type asks for its own Set fields', () {
    String fields(ExerciseType t) => [
          if (t.hasWeight) 'kg',
          if (t.hasReps) 'reps',
          if (t.hasDuration) 'time',
          if (t.hasDistance) 'km',
        ].join(' ');
    expect({for (final t in ExerciseType.values) t: fields(t)}, {
      ExerciseType.weightReps: 'kg reps',
      ExerciseType.bodyweightReps: 'reps',
      ExerciseType.weightedBodyweight: 'kg reps',
      ExerciseType.assistedBodyweight: 'kg reps',
      ExerciseType.duration: 'time',
      ExerciseType.weightDuration: 'kg time',
      ExerciseType.distanceDuration: 'time km',
      ExerciseType.weightDistance: 'kg km',
    });
  });

  test('a finished Workout stores its duration and appears in past Workouts, newest first', () async {
    final clock = FakeClock(DateTime(2026, 12, 8, 7));
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    final monday = await app.workoutLog.startWorkout();
    clock.time = DateTime(2026, 12, 8, 7, 52, 30);
    await app.workoutLog.finishWorkout(monday);

    clock.time = DateTime(2026, 12, 10, 18);
    final today = await app.workoutLog.startWorkout();
    expect((await app.workoutLog.activeWorkout())!.id, today);
    clock.time = DateTime(2026, 12, 10, 19, 5);
    await app.workoutLog.finishWorkout(today);

    expect(await app.workoutLog.activeWorkout(), isNull);
    expect([for (final w in await app.workoutLog.pastWorkouts()) (w.startedAt, w.duration)], [
      (DateTime(2026, 12, 10, 18), const Duration(hours: 1, minutes: 5)),
      (DateTime(2026, 12, 8, 7), const Duration(minutes: 52, seconds: 30)),
    ]);
    await app.close();
  });

  test('the user reorders and removes Exercises in a Workout, and their Sets go with them', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: FakeClock(DateTime(2026, 12, 10, 18)));
    final w = await app.workoutLog.startWorkout();
    final squat = await app.workoutLog.addExercise(w, await exerciseId(app, 'Barbell Full Squat'));
    final bench = await app.workoutLog.addExercise(w, await exerciseId(app, 'Barbell Bench Press - Medium Grip'));
    final plank = await app.workoutLog.addExercise(w, await exerciseId(app, 'Plank'));
    await app.workoutLog.addSet(plank, durationSeconds: 60);
    await app.workoutLog.addSet(bench, weightKg: 80, reps: 5);

    await app.workoutLog.moveExercise(plank, 0);
    Future<List<String>> names() async =>
        [for (final e in (await app.workoutLog.workout(w)).exercises) e.exercise.name];
    expect(await names(), ['Plank', 'Barbell Full Squat', 'Barbell Bench Press - Medium Grip']);
    await app.workoutLog.moveExercise(plank, 2);
    expect(await names(), ['Barbell Full Squat', 'Barbell Bench Press - Medium Grip', 'Plank']);

    await app.workoutLog.removeExercise(squat);
    await app.workoutLog.moveExercise(plank, 0);
    final exercises = (await app.workoutLog.workout(w)).exercises;
    expect([for (final e in exercises) (e.exercise.name, e.sets.length)],
        [('Plank', 1), ('Barbell Bench Press - Medium Grip', 1)]);
    expect(exercises.first.sets.single.durationSeconds, 60);
    await app.close();
  });

  test('the user edits a past Workout: its Sets, start time and duration', () async {
    final clock = FakeClock(DateTime(2026, 12, 9, 18));
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    final w = await app.workoutLog.startWorkout();
    final pullUps = await app.workoutLog.addExercise(w, await exerciseId(app, 'Band Assisted Pull-Up'));
    final typo = await app.workoutLog.addSet(pullUps, weightKg: 20, reps: 80);
    final extra = await app.workoutLog.addSet(pullUps, weightKg: 20, reps: 6);
    clock.time = DateTime(2026, 12, 9, 18, 40);
    await app.workoutLog.finishWorkout(w, tickAll: true);

    await app.workoutLog.updateSet(typo, type: SetType.failure, weightKg: 15, reps: 8);
    await app.workoutLog.removeSet(extra);
    await app.workoutLog.editWorkout(w,
        startedAt: DateTime(2026, 12, 9, 17, 30), duration: const Duration(minutes: 45));

    final past = (await app.workoutLog.pastWorkouts()).single;
    expect((past.startedAt, past.duration), (DateTime(2026, 12, 9, 17, 30), const Duration(minutes: 45)));
    expect([for (final s in past.exercises.single.sets) (s.type, s.weightKg, s.reps)],
        [(SetType.failure, 15.0, 8)]);
    await app.close();
  });

  test('the user deletes a past Workout, and an unwanted Workout in progress', () async {
    final clock = FakeClock(DateTime(2026, 12, 9, 18));
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    final keep = await app.workoutLog.startWorkout();
    await app.workoutLog.finishWorkout(keep);
    final old = await app.workoutLog.startWorkout();
    final squat = await app.workoutLog.addExercise(old, await exerciseId(app, 'Barbell Full Squat'));
    await app.workoutLog.addSet(squat, weightKg: 100, reps: 5);
    await app.workoutLog.finishWorkout(old);
    await app.workoutLog.deleteWorkout(old);
    expect([for (final w in await app.workoutLog.pastWorkouts()) w.id], [keep]);

    final abandoned = await app.workoutLog.startWorkout();
    await app.workoutLog.deleteWorkout(abandoned);
    expect(await app.workoutLog.activeWorkout(), isNull);
    await app.close();
  });
}
