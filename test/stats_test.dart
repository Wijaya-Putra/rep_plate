import 'dart:convert';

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

  late AppLayer app;
  late FakeClock clock;
  setUp(() async {
    clock = FakeClock(DateTime(2026, 12, 7, 18));
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    await app.saveProfile(
      const Profile(
        sex: Sex.male,
        ageYears: 30,
        heightCm: 180,
        weightKg: 80,
        activity: ActivityLevel.moderate,
        goal: Goal.lose,
        rateKgPerWeek: 0.5,
      ),
    );
  });
  tearDown(() => app.close());

  Future<int> exercise(String name, ExerciseType type) async =>
      (await app.training.createExercise(name: name, type: type)).id;

  /// Logs one finished Workout of [hours] with the Sets of one Exercise.
  Future<int> workout(
    int exerciseId,
    List<(SetType, double?, int)> sets, {
    double hours = 1,
  }) async {
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, exerciseId);
    for (final (t, kg, reps) in sets) {
      await app.workoutLog.addSet(e, type: t, weightKg: kg, reps: reps);
    }
    clock.time = clock.time.add(Duration(minutes: (hours * 60).round()));
    await app.workoutLog.finishWorkout(w, tickAll: true);
    return w;
  }

  test(
    'Volume skips warm-ups; Bodyweight and Assisted add 0 and show total reps',
    () async {
      final bench = await exercise('Bench', ExerciseType.weightReps);
      final w = await workout(bench, [
        (SetType.warmUp, 40, 10),
        (SetType.normal, 80, 5),
        (SetType.failure, 70, 6),
      ]);
      final s = await app.trainingStats.summary(w);
      expect((s.volumeKg, s.totalReps), (80 * 5 + 70 * 6, 11));

      final pull = await exercise('Pull', ExerciseType.bodyweightReps);
      final p = await app.trainingStats.summary(
        await workout(pull, [
          (SetType.normal, null, 8),
          (SetType.normal, null, 7),
        ]),
      );
      expect((p.volumeKg, p.totalReps), (0, 15));

      final assisted = await exercise(
        'Assisted',
        ExerciseType.assistedBodyweight,
      );
      final a = await app.trainingStats.summary(
        await workout(assisted, [(SetType.normal, 20, 5)]),
      );
      expect((a.volumeKg, a.totalReps), (0, 5));
    },
  );

  test('calories burned = MET x body kg x hours', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    final w = await workout(bench, [(SetType.normal, 80, 5)], hours: 0.5);
    expect(
      (await app.trainingStats.summary(w)).caloriesBurnt,
      closeTo(weightTrainingMet * 80 * 0.5, 0.01),
    );
    expect((await app.trainingStats.summary(w)).caloriesBurntIsEstimate, isTrue);
    expect(await app.calorieTarget(), 2209);
  });

  test('one hour on the treadmill gives a realistic value, from the MET of that Exercise', () async {
    final run = (await app.training.exercises(query: 'Running, Treadmill')).single;
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, run.id);
    await app.workoutLog.addSet(e, type: SetType.normal, durationSeconds: 3600);
    clock.time = clock.time.add(const Duration(hours: 1));
    await app.workoutLog.finishWorkout(w, tickAll: true);
    final kcal = (await app.trainingStats.summary(w)).caloriesBurnt!;
    expect(kcal, closeTo(9.8 * 80, 0.01));
  });

  test('time left of the Workout clock uses the strength MET and is never negative', () async {
    final run = (await app.training.exercises(query: 'Running, Treadmill')).single;
    Future<double> kcalOf({required int setSeconds, required int clockMinutes}) async {
      final w = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(w, run.id);
      await app.workoutLog.addSet(e, type: SetType.normal, durationSeconds: setSeconds);
      clock.time = clock.time.add(Duration(minutes: clockMinutes));
      await app.workoutLog.finishWorkout(w, tickAll: true);
      return (await app.trainingStats.summary(w)).caloriesBurnt!;
    }

    // 30 min of run, 30 min left at the strength MET.
    expect(await kcalOf(setSeconds: 1800, clockMinutes: 60), closeTo((9.8 + 5.0) * 80 * 0.5, 0.01));
    // Set time longer than the clock: nothing left, no negative part.
    expect(await kcalOf(setSeconds: 3600, clockMinutes: 30), closeTo(9.8 * 80, 0.01));
  });

  test('a custom Exercise uses the MET of its Effort in Calories Burnt; Moderate is the default', () async {
    Future<double> hourOf(Exercise exercise) async {
      final w = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(w, exercise.id);
      await app.workoutLog.addSet(e, type: SetType.normal, durationSeconds: 3600);
      clock.time = clock.time.add(const Duration(hours: 1));
      await app.workoutLog.finishWorkout(w, tickAll: true);
      return (await app.trainingStats.summary(w)).caloriesBurnt!;
    }

    Future<Exercise> custom(String name, Effort effort) =>
        app.training.createExercise(name: name, type: ExerciseType.duration, effort: effort);

    // One hour at 80 kg: MET 3.5, 5.0 and 8.0.
    final light = await custom('Tai chi', Effort.light);
    expect(await hourOf(light), closeTo(280, 0.01));
    expect(await hourOf(await custom('Hula hoop', Effort.moderate)), closeTo(400, 0.01));
    expect(await hourOf(await custom('Battle ropes', Effort.vigorous)), closeTo(640, 0.01));
    final standard = await app.training.createExercise(name: 'Default', type: ExerciseType.duration);
    expect(await hourOf(standard), closeTo(400, 0.01));

    final harder =
        await app.training.updateExercise(light.id, name: 'Tai chi', type: light.type, effort: Effort.vigorous);
    expect(await hourOf(harder), closeTo(640, 0.01));
    final renamed = await app.training.updateExercise(light.id, name: 'Fast tai chi', type: light.type);
    expect(await hourOf(renamed), closeTo(640, 0.01), reason: 'an edit without an Effort keeps the old one');
  });

  test('every built-in Exercise has its own MET', () async {
    final all = await app.training.exercises();
    expect(all.every((e) => e.met != null && e.met! > 0), isTrue);
    expect(all.map((e) => e.met).toSet().length, greaterThan(5));
  });

  group('a library from before MET existed: every estimate has the right MET, a typed value stays', () {
    late AppDatabase db;
    late AppLayer phone;
    late int run, typed;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      phone = AppLayer(db, clock: clock);
      await phone.saveProfile((await app.profile())!);
      final treadmill = (await phone.training.exercises(query: 'Running, Treadmill')).single;
      Future<int> hour() async {
        final w = await phone.workoutLog.startWorkout();
        final e = await phone.workoutLog.addExercise(w, treadmill.id);
        await phone.workoutLog.addSet(e, durationSeconds: 3600);
        clock.time = clock.time.add(const Duration(hours: 1));
        await phone.workoutLog.finishWorkout(w, tickAll: true);
        return w;
      }

      run = await hour();
      typed = await hour();
      await phone.workoutLog.setCaloriesBurnt(typed, 123);
    });
    tearDown(() => phone.close());

    // One hour at 80 kg and MET 9.8.
    final estimates = <String, Future<double?> Function(AppLayer)>{
      'the summary': (a) async => (await a.trainingStats.summary(run)).caloriesBurnt,
      'a new duration': (a) async => (await a.trainingStats.estimateFor(run, const Duration(hours: 1)))?.toDouble(),
      'the day': (a) async => await a.trainingStats.caloriesBurntOn(DateTime(2026, 12, 7)) - 123,
      'the recent Workouts': (a) async =>
          (await a.trainingStats.recent()).firstWhere((r) => r.workout.id == run).summary.caloriesBurnt,
    };
    for (final MapEntry(key: name, value: estimate) in estimates.entries) {
      test('$name after an upgrade', () async {
        await db.customStatement('UPDATE exercises SET met = NULL');
        final upgraded = AppLayer(db, clock: clock);
        expect(await estimate(upgraded), closeTo(784, 0.01));
        expect((await upgraded.trainingStats.summary(typed)).caloriesBurnt, 123);
      });

      test('$name after the import of an old backup, without a restart', () async {
        final backup = jsonDecode(await phone.backup.export()) as Map<String, dynamic>;
        for (final row in backup['tables']['exercises'] as List) {
          (row as Map).remove('met');
        }
        expect(await estimate(phone), closeTo(784, 0.01)); // the METs were filled before the import
        await phone.backup.import(jsonEncode(backup));
        expect(await estimate(phone), closeTo(784, 0.01));
        expect((await phone.trainingStats.summary(typed)).caloriesBurnt, 123);
      });
    }
  });

  test('the Exercise library is there after the import of a backup from before it was opened', () async {
    final empty = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    addTearDown(empty.close);
    final backup = await empty.backup.export();
    expect(await app.training.exercises(), isNotEmpty);
    await app.backup.import(backup);
    expect(await app.training.exercises(), isNotEmpty);
  });

  test('a typed Calories Burnt replaces the estimate, clears back to it, and leaves the Calorie Target alone',
      () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    final w = await workout(bench, [(SetType.normal, 80, 5)], hours: 0.5);
    final target = await app.calorieTarget();

    await app.workoutLog.setCaloriesBurnt(w, 123);
    var s = await app.trainingStats.summary(w);
    expect((s.caloriesBurnt, s.caloriesBurntIsEstimate), (123, false));
    expect(await app.calorieTarget(), target);

    await app.workoutLog.setCaloriesBurnt(w, null);
    s = await app.trainingStats.summary(w);
    expect(s.caloriesBurnt, closeTo(200, 0.01));
    expect(s.caloriesBurntIsEstimate, isTrue);
  });

  test('a Workout from before the update (no stored value) shows the estimate and keeps its data', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE workouts (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'started_at INTEGER NOT NULL, duration_seconds INTEGER)');
      raw.execute('INSERT INTO workouts (started_at, duration_seconds) VALUES (1765000000, 3600)');
      raw.execute('PRAGMA user_version = 7');
    }));
    final old = AppLayer(db, clock: clock);
    await old.saveProfile(const Profile(
        sex: Sex.male,
        ageYears: 30,
        heightCm: 180,
        weightKg: 80,
        activity: ActivityLevel.moderate,
        goal: Goal.lose,
        rateKgPerWeek: 0.5));
    final s = await old.trainingStats.summary(1);
    expect((s.caloriesBurnt, s.caloriesBurntIsEstimate), (weightTrainingMet * 80, true));
    expect((await old.workoutLog.workout(1)).duration, const Duration(hours: 1));
    await old.close();
  });

  test('Personal Records skip warm-ups', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    await workout(bench, [
      (SetType.warmUp, 200, 1),
      (SetType.normal, 80, 5),
      (SetType.normal, 90, 3),
    ]);
    await workout(bench, [(SetType.normal, 80, 8)]);
    final r = await app.trainingStats.records(bench);
    expect(r.bestWeightKg, 90);
    expect(
      r.bestOneRepMaxKg,
      closeTo(80 * (1 + 8 / 30), 0.001),
    ); // 101.33 beats 90 x 1.1 = 99
    expect(r.mostRepsAtWeight, {80: 8, 90: 3});
    expect(r.bestSetVolumeKg, 640);
    expect((await app.trainingStats.history(bench)).map((h) => h.sets.length), [
      1,
      3,
    ]);
  });

  test('the best Set has the most weight, then the most reps; history has the top weight and Workout name', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    final first = await workout(bench, [(SetType.warmUp, 100, 1), (SetType.normal, 80, 5), (SetType.normal, 80, 6)]);
    await app.workoutLog.renameWorkout(first, 'Push day');
    await workout(bench, [(SetType.normal, 70, 12)]);
    await workout(bench, [(SetType.warmUp, 40, 10)]);
    final best = (await app.trainingStats.records(bench)).bestSet!;
    expect((best.weightKg, best.reps), (80, 6));
    final history = await app.trainingStats.history(bench);
    expect([for (final h in history) (h.name, h.topWeightKg)], [('Workout', null), ('Workout', 70), ('Push day', 80)]);
  });

  test('the best Set fits the Exercise Type', () async {
    final assisted = await exercise('Assisted', ExerciseType.assistedBodyweight);
    await workout(assisted, [(SetType.normal, 30, 9), (SetType.normal, 20, 5), (SetType.normal, null, 8)]);
    expect((await app.trainingStats.records(assisted)).bestSet!.weightKg, 20);
    expect((await app.trainingStats.history(assisted)).single.topWeightKg, 20);

    final run = await exercise('Run', ExerciseType.distanceDuration);
    final w = await app.workoutLog.startWorkout();
    final e = await app.workoutLog.addExercise(w, run);
    for (final (km, s) in [(5.0, 1800), (5.0, 1500), (3.0, 600)]) {
      await app.workoutLog.addSet(e, distanceKm: km, durationSeconds: s);
    }
    await app.workoutLog.finishWorkout(w, tickAll: true);
    expect((await app.trainingStats.records(run)).bestSet!.durationSeconds, 1500);
  });

  test('for Assisted Bodyweight the lowest assistance is the record', () async {
    final assisted = await exercise(
      'Assisted',
      ExerciseType.assistedBodyweight,
    );
    await workout(assisted, [
      (SetType.normal, 30, 5),
      (SetType.normal, 20, 5),
      (SetType.warmUp, 5, 5),
    ]);
    expect((await app.trainingStats.records(assisted)).bestWeightKg, 20);
  });

  test('weekly series: Duration, Volume and Reps per Monday-start week, oldest first', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    // Mon 7 Dec 2026 is "now". Last week: Mon 30 Nov.
    clock.time = DateTime(2026, 12, 2, 10);
    await workout(bench, [(SetType.normal, 100, 3), (SetType.warmUp, 20, 10)], hours: 0.5);
    clock.time = DateTime(2026, 12, 7, 9);
    await workout(bench, [(SetType.normal, 80, 5)], hours: 1);
    await workout(bench, [(SetType.normal, 60, 10)], hours: 1);
    final now = DateTime(2026, 12, 7, 18);
    final stats = app.trainingStats;
    expect(await stats.weeklySeries(WeekMeasure.volume, now: now, weeks: 3), [0, 300, 1000]);
    expect(await stats.weeklySeries(WeekMeasure.reps, now: now, weeks: 3), [0, 3, 15]);
    expect(await stats.weeklySeries(WeekMeasure.duration, now: now, weeks: 3), [0, 30, 120]);
  });

  test('caloriesBurntOn adds the Workouts of one day; recent marks Personal Records', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    clock.time = DateTime(2026, 12, 1, 9);
    await workout(bench, [(SetType.normal, 80, 5)]);
    clock.time = DateTime(2026, 12, 7, 9);
    await workout(bench, [(SetType.normal, 90, 5)]);
    final stats = app.trainingStats;
    expect(await stats.caloriesBurntOn(DateTime(2026, 12, 7)), 5.0 * 80 * 1);
    expect(await stats.caloriesBurntOn(DateTime(2026, 12, 5)), 0);
    final recent = await stats.recent(limit: 5);
    expect([for (final r in recent) r.personalRecords], [1, 0]);
    expect(recent.first.summary.volumeKg, 450);
  });

  test('estimateFor gives the estimate of another duration', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    final w = await workout(bench, [(SetType.normal, 80, 5)]);
    expect(await app.trainingStats.estimateFor(w, const Duration(minutes: 30)), (weightTrainingMet * 80 / 2).round());
  });

  test('the Calories Burnt estimate uses the newest Weight Entry, else the profile weight', () async {
    final bench = await exercise('Bench', ExerciseType.weightReps);
    final w = await workout(bench, [(SetType.normal, 80, 5)]);
    expect((await app.trainingStats.summary(w)).caloriesBurnt, closeTo(weightTrainingMet * 80, 0.01));
    await app.review.logWeight(70, date: DateTime(2026, 12, 1));
    await app.review.logWeight(75, date: DateTime(2026, 12, 5));
    expect((await app.trainingStats.summary(w)).caloriesBurnt, closeTo(weightTrainingMet * 75, 0.01));
  });
}
