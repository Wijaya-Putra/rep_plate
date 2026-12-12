import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 2, 18);
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  final clock = _Clock();
  late Exercise bench, row;
  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    bench = await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps);
    row = await app.training.createExercise(name: 'Row', type: ExerciseType.weightReps);
  });
  tearDown(() => app.close());

  /// A finished one-hour Workout on [day] with a Bench Set of each (kg, reps).
  Future<int> workout(DateTime day, List<(double, int)> sets) async {
    clock.time = day;
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, bench.id);
    for (final (kg, reps) in sets) {
      await app.workoutLog.addSet(e, weightKg: kg, reps: reps);
    }
    clock.time = day.add(const Duration(hours: 1));
    await app.workoutLog.finishWorkout(w, tickAll: true);
    return w;
  }

  test('a past Workout marks the Sets that beat all earlier Workouts', () async {
    await workout(DateTime(2026, 11, 30), [(70, 5)]);
    await workout(DateTime(2026, 12, 2), [(60, 8), (80, 3), (80, 5)]);
    await workout(DateTime(2026, 12, 4), [(80, 5)]);
    final all = await app.trainingStats.recent(limit: null);
    expect([for (final r in all) r.personalRecords], [0, 1, 0]); // newest first; the first one beats nothing
    final record = all[1].records[bench.id]!;
    expect((record.weightKg, record.reps), (80, 5));
  });

  test('Repeat copies name, Exercises, Sets and Supersets into a new unticked Workout', () async {
    final old = await workout(DateTime(2026, 12, 2), [(80, 5)]);
    await app.workoutLog.renameWorkout(old, 'Push day');
    final first = (await app.workoutLog.workout(old)).exercises.single.id;
    final second = await app.workoutLog.addExercise(old, row.id);
    await app.workoutLog.addSet(second, type: SetType.warmUp, weightKg: 40, reps: 10);
    await app.workoutLog.linkSuperset(first, second);
    await app.workoutLog.setNote(first, 'Felt heavy');

    clock.time = DateTime(2026, 12, 9, 18);
    final w = await app.workoutLog.workout(await app.workoutLog.repeatWorkout(old));
    expect((w.name, w.startedAt, w.duration), ('Push day', DateTime(2026, 12, 9, 18), null));
    expect([for (final e in w.exercises) e.exercise.name], ['Bench', 'Row']);
    expect(w.exercises[0].supersetGroup, isNotNull);
    expect(w.exercises[1].supersetGroup, w.exercises[0].supersetGroup);
    expect(w.exercises[0].note, isNull); // a note belongs to one Workout
    expect([for (final e in w.exercises) for (final s in e.sets) (s.type, s.weightKg, s.reps, s.done)],
        [(SetType.normal, 80, 5, false), (SetType.warmUp, 40, 10, false)]);
  });

  test('saving a past Workout changes name, date, duration, Exercises and Sets', () async {
    final id = await workout(DateTime(2026, 12, 2), [(80, 5), (80, 4)]);
    final bencher = (await app.workoutLog.workout(id)).exercises.single;
    final rower = await app.workoutLog.addExercise(id, row.id);
    await app.workoutLog.linkSuperset(bencher.id, rower);
    await app.workoutLog.setNote(bencher.id, 'Pause');

    await app.workoutLog.saveWorkout(id,
        name: 'Chest',
        startedAt: DateTime(2026, 12, 1, 7),
        duration: const Duration(minutes: 40),
        exercises: [
          (
            id: bencher.id,
            exerciseId: bench.id,
            sets: [(type: SetType.normal, weightKg: 82.5, reps: 5, durationSeconds: null, distanceKm: null)],
          ),
        ]);
    final w = await app.workoutLog.workout(id);
    expect((w.name, w.startedAt, w.duration), ('Chest', DateTime(2026, 12, 1, 7), const Duration(minutes: 40)));
    final e = w.exercises.single;
    expect((e.note, e.supersetGroup), ('Pause', null)); // a Superset needs two Exercises
    expect([for (final s in e.sets) (s.weightKg, s.reps, s.done)], [(82.5, 5, true)]);

    await app.workoutLog.saveWorkout(id, name: 'Chest', startedAt: w.startedAt, duration: w.duration!, exercises: [
      (id: e.id, exerciseId: bench.id, sets: const []),
      (id: null, exerciseId: row.id, sets: [(type: SetType.normal, weightKg: 50, reps: 8, durationSeconds: null, distanceKm: null)]),
    ]);
    final after = await app.workoutLog.workout(id);
    expect([for (final x in after.exercises) (x.exercise.name, x.sets.length)], [('Bench', 0), ('Row', 1)]);
    expect(after.exercises.last.sets.single.done, isTrue);
  });

  test('Log a workout on a past day creates a finished, empty Workout on that day', () async {
    final id = await app.workoutLog.logPastWorkout(DateTime(2026, 11, 20));
    final w = await app.workoutLog.workout(id);
    expect((w.startedAt, w.duration, w.name), (DateTime(2026, 11, 20, 12), Duration.zero, 'Workout'));
    expect(await app.workoutLog.activeWorkout(), isNull);
  });
}
