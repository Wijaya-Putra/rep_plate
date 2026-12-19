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

  test('a Workout started from a Routine has its Exercises and target Sets, and changing it leaves the Routine', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: FakeClock(DateTime(2026, 12, 10, 18)));
    final push = await app.routines.create('Push Day');
    final bench = await app.routines.addExercise(push, await exerciseId(app, 'Barbell Bench Press - Medium Grip'));
    await app.routines.addSet(bench, type: SetType.warmUp, weightKg: 40, reps: 10);
    await app.routines.addSet(bench, weightKg: 80, reps: 5);
    final plank = await app.routines.addExercise(push, await exerciseId(app, 'Plank'));
    await app.routines.addSet(plank, durationSeconds: 60);

    final w = await app.workoutLog.startWorkout(routineId: push);
    final started = await app.workoutLog.workout(w);
    expect([
      for (final e in started.exercises)
        '${e.exercise.name}: ${[for (final s in e.sets) '${s.type.label} ${s.weightKg} ${s.reps} ${s.durationSeconds} ${s.done}']}'
    ], [
      'Barbell Bench Press - Medium Grip: [Warm-up 40.0 10 null false, Normal 80.0 5 null false]',
      'Plank: [Normal null null 60 false]',
    ]);

    await app.workoutLog.updateSet(started.exercises.first.sets.last.id, type: SetType.normal, weightKg: 90, reps: 3);
    await app.workoutLog.removeExercise(started.exercises.last.id);
    final routine = await app.routines.routine(push);
    expect([for (final e in routine.exercises) (e.exercise.name, e.sets.length)],
        [('Barbell Bench Press - Medium Grip', 2), ('Plank', 1)]);
    expect(routine.exercises.first.sets.last.weightKg, 80);
    await app.close();
  });

  test('the user renames, reorders and deletes Routines and their Exercises', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    final a = await app.routines.create('A');
    final b = await app.routines.create('B');
    final c = await app.routines.create('C');
    await app.routines.move(c, 0);
    await app.routines.rename(b, 'Pull Day');
    await app.routines.delete(a);
    expect([for (final r in await app.routines.all()) r.name], ['C', 'Pull Day']);

    final squat = await app.routines.addExercise(b, await exerciseId(app, 'Barbell Full Squat'));
    await app.routines.addExercise(b, await exerciseId(app, 'Plank'));
    await app.routines.addSet(squat, weightKg: 100, reps: 5);
    await app.routines.moveExercise(squat, 1);
    expect([for (final e in (await app.routines.routine(b)).exercises) e.exercise.name], ['Plank', 'Barbell Full Squat']);
    await app.routines.removeExercise(squat);
    expect([for (final e in (await app.routines.routine(b)).exercises) e.exercise.name], ['Plank']);
    await app.close();
  });

  test('each Exercise shows the Sets of its latest finished Workout as the previous result', () async {
    final clock = FakeClock(DateTime(2026, 12, 1, 18));
    final app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    final bench = await exerciseId(app, 'Barbell Bench Press - Medium Grip');
    expect(await app.workoutLog.previousSets(bench), isEmpty);

    Future<void> train(DateTime day, double kg) async {
      clock.time = day;
      final w = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(w, bench);
      await app.workoutLog.addSet(e, weightKg: kg, reps: 5);
      await app.workoutLog.addSet(e, weightKg: kg + 5, reps: 3);
      clock.time = day.add(const Duration(hours: 1));
      await app.workoutLog.finishWorkout(w, tickAll: true);
    }

    await train(DateTime(2026, 12, 1, 18), 70);
    await train(DateTime(2026, 12, 8, 18), 80);
    final inProgress = await app.workoutLog.startWorkout();
    await app.workoutLog.addSet(await app.workoutLog.addExercise(inProgress, bench), weightKg: 999, reps: 1);

    expect([for (final s in await app.workoutLog.previousSets(bench)) (s.weightKg, s.reps)], [(80.0, 5), (85.0, 3)]);
    await app.close();
  });

  test('Routines survive a backup round trip', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    final id = await app.routines.create('Legs');
    await app.routines.addSet(await app.routines.addExercise(id, await exerciseId(app, 'Barbell Full Squat')), reps: 5);
    final json = await app.backup.export();
    await app.routines.delete(id);
    await app.backup.import(json);
    expect((await app.routines.all()).single.exercises.single.sets.single.reps, 5);
    await app.close();
  });

  Future<List<String>> plan(AppLayer app, int id) async => [
        for (final e in (await app.routines.routine(id)).exercises)
          '${e.exercise.name} ${e.exercise.restSeconds}: ${[for (final s in e.sets) '${s.type.label} ${s.weightKg} ${s.reps}']}'
      ];

  test('save replaces the name, the order, the Sets and the picked rest times of a Routine', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(app.close);
    final id = await app.routines.create('Push Day');
    final bench = await app.routines.addExercise(id, await exerciseId(app, 'Barbell Bench Press - Medium Grip'));
    await app.routines.addSet(bench, weightKg: 60, reps: 8);
    await app.routines.addExercise(id, await exerciseId(app, 'Plank'));

    final drafts = [for (final e in (await app.routines.routine(id)).exercises) RoutineExerciseDraft.of(e)];
    drafts.first.sets.single.weightKg = 62.5;
    drafts.first.sets.add(RoutineSetDraft(type: SetType.dropSet, reps: 6));
    drafts.first.rest = Duration.zero;
    await app.routines.save(id, name: 'Chest', exercises: drafts.reversed.toList());

    expect((await app.routines.routine(id)).name, 'Chest');
    expect(await plan(app, id), [
      'Plank null: []',
      'Barbell Bench Press - Medium Grip 0: [Normal 62.5 8, Drop set null 6]',
    ]);
  });

  test('duplicate puts a copy of a Routine at the end of the list', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(app.close);
    final id = await app.routines.create('Push Day');
    final bench = await app.routines.addExercise(id, await exerciseId(app, 'Barbell Bench Press - Medium Grip'));
    await app.routines.addSet(bench, type: SetType.warmUp, weightKg: 40, reps: 10);
    await app.routines.create('Legs');

    final copy = await app.routines.duplicate(id);

    expect([for (final r in await app.routines.all()) r.name], ['Push Day', 'Legs', 'Push Day copy']);
    expect(await plan(app, copy), ['Barbell Bench Press - Medium Grip null: [Warm-up 40.0 10]']);
    expect((await plan(app, id)).length, 1);
  });

  test('a Rep Range saves and loads; empty Max is a fixed number; Max below Min is refused', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    final id = await app.routines.create('Push');
    final bench = await exerciseId(app, 'Barbell Bench Press - Medium Grip');
    Future<List<(int?, int?)>> saved() async => [
          for (final s in (await app.routines.routine(id)).exercises.single.sets) (s.reps, s.maxReps)
        ];
    await app.routines.save(id, name: 'Push', exercises: [
      RoutineExerciseDraft((await app.training.exercises(query: 'Barbell Bench Press')).firstWhere((e) => e.id == bench), [
        RoutineSetDraft(reps: 8, maxReps: 12),
        RoutineSetDraft(reps: 5),
      ]),
    ]);
    expect(await saved(), [(8, 12), (5, null)]);
    final ex = (await app.routines.routine(id)).exercises.single.exercise;
    expect(
        () => app.routines.save(id, name: 'Push', exercises: [
              RoutineExerciseDraft(ex, [RoutineSetDraft(reps: 10, maxReps: 8)])
            ]),
        throwsArgumentError);
    expect(await saved(), [(8, 12), (5, null)]);
    await app.close();
  });

  test('a Set of a Workout started from a ranged Routine has an empty reps field, the range as target, and saves one integer',
      () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    final id = await app.routines.create('Push');
    final item = await app.routines.addExercise(id, await exerciseId(app, 'Barbell Bench Press - Medium Grip'));
    await app.routines.addSet(item, reps: 8, maxReps: 12);
    await app.routines.addSet(item, reps: 5);
    final w = await app.workoutLog.startWorkout(routineId: id);
    final sets = (await app.workoutLog.workout(w)).exercises.single.sets;
    expect([for (final s in sets) (s.reps, s.targetMinReps, s.targetMaxReps)], [(null, 8, 12), (5, null, null)]);
    await app.workoutLog.updateSet(sets.first.id, type: SetType.normal, reps: 10);
    expect((await app.workoutLog.workout(w)).exercises.single.sets.first.reps, 10);
    await app.close();
  });

  test('a Routine has the dumbbell until an icon is saved, and a duplicate keeps the icon', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    final id = await app.routines.create('Push Day');
    expect((await app.routines.routine(id)).icon, RoutineIcon.dumbbell);
    await app.routines.save(id, name: 'Push Day', icon: RoutineIcon.trophy, exercises: []);
    expect((await app.routines.routine(id)).icon, RoutineIcon.trophy);
    final copy = await app.routines.duplicate(id);
    expect((await app.routines.routine(copy)).icon, RoutineIcon.trophy);
    await app.close();
  });
}
