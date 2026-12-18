import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/workout_screen.dart';

class _Clock implements Clock {
  DateTime time = DateTime.now().subtract(const Duration(days: 2));
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  late AppDatabase db;
  late _Clock clock;
  late int bench;
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    app = AppLayer(db, clock: clock = _Clock());
    bench = (await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps)).id;
  });
  tearDown(() => app.close());

  Future<int> finished(List<(SetType, double)> sets) async {
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, bench);
    for (final (t, kg) in sets) {
      final id = await app.workoutLog.addSet(e, weightKg: kg, reps: 5, type: t);
      await app.workoutLog.tickSet(id);
    }
    await app.workoutLog.finishWorkout(w);
    return w;
  }

  test('previous Sets of a finished Workout, in order', () async {
    await finished([(SetType.normal, 60), (SetType.normal, 70), (SetType.normal, 80)]);
    expect([for (final s in await app.workoutLog.previousSets(bench)) s.weightKg], [60, 70, 80]);
  });

  test('a finished Workout with no stored duration still counts', () async {
    final w = await finished([(SetType.normal, 60)]);
    await db.customStatement('UPDATE workouts SET duration_seconds = NULL WHERE id = $w');
    clock.time = clock.time.add(const Duration(days: 1));
    await app.workoutLog.startWorkout();
    expect([for (final s in await app.workoutLog.previousSets(bench)) s.weightKg], [60]);
  });

  test('Set n maps to previous Set n, not shifted by a warm-up', () async {
    await finished([(SetType.warmUp, 40), (SetType.normal, 60), (SetType.normal, 70)]);
    final previous = await app.workoutLog.previousSets(bench);
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, bench);
    for (final t in [SetType.normal, SetType.normal, SetType.normal]) {
      await app.workoutLog.addSet(e, type: t);
    }
    final sets = (await app.workoutLog.workout(w)).exercises.single.sets;
    expect([for (var i = 0; i < 3; i++) previousFor(sets, i, previous)?.weightKg], [60, 70, null]);
  });
}
