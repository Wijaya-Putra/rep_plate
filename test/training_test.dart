import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

AppLayer memoryApp() => AppLayer(AppDatabase(NativeDatabase.memory()));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the built-in library finds an Exercise by part of its name', () async {
    final app = memoryApp();
    final found = await app.training.exercises(query: 'bench press - medium');
    expect(found.map((e) => e.name), contains('Barbell Bench Press - Medium Grip'));
    await app.close();
  });

  // free-exercise-db has 880 entries; 873 have images (7, such as Burpees, have none upstream).
  test('all 880 free-exercise-db Exercises and their images are bundled in the app', () async {
    final app = memoryApp();
    final all = await app.training.exercises();
    expect(all, hasLength(880));
    expect(all.where((e) => e.images.isNotEmpty), hasLength(873));
    final bundled = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    final images = all.expand((e) => e.images).toList();
    expect(images, hasLength(1746));
    expect(images.where((path) => !bundled.contains(path)), isEmpty);
    await app.close();
  });

  test('each built-in Exercise has the Exercise Type that fits how it is measured', () async {
    final app = memoryApp();
    final types = {for (final e in await app.training.exercises()) e.name: e.type};
    expect(types, containsPair('Barbell Bench Press - Medium Grip', ExerciseType.weightReps));
    expect(types, containsPair('Pushups', ExerciseType.bodyweightReps));
    expect(types, containsPair('Weighted Pull Ups', ExerciseType.weightedBodyweight));
    expect(types, containsPair('Band Assisted Pull-Up', ExerciseType.assistedBodyweight));
    expect(types, containsPair('Plank', ExerciseType.duration));
    expect(types, containsPair('Running, Treadmill', ExerciseType.distanceDuration));
    expect(types, containsPair("Farmer's Walk", ExerciseType.weightDistance));
    expect(types, containsPair('Burpees', ExerciseType.duration));
    await app.close();
  });

  test('a custom Exercise can have any of the 8 Exercise Types and is found like a built-in one',
      () async {
    final app = memoryApp();
    expect(ExerciseType.values.map((t) => t.label), [
      'Weight & Reps',
      'Bodyweight Reps',
      'Weighted Bodyweight',
      'Assisted Bodyweight',
      'Duration',
      'Weight & Duration',
      'Distance & Duration',
      'Weight & Distance',
    ]);
    for (final type in ExerciseType.values) {
      await app.training.createExercise(name: 'My ${type.label}', type: type);
    }
    final mine = await app.training.exercises(query: 'my ');
    expect({for (final e in mine) e.name: e.type},
        {for (final t in ExerciseType.values) 'My ${t.label}': t});
    await app.close();
  });

  test('filters by muscle and equipment narrow the library and include custom Exercises',
      () async {
    final app = memoryApp();
    await app.training.createExercise(
        name: 'Sandbag Hug Squat', type: ExerciseType.weightReps, equipment: 'other', muscle: 'quadriceps');
    expect(await app.training.muscles(), containsAll(['chest', 'quadriceps', 'lats']));
    expect(await app.training.equipment(), containsAll(['barbell', 'dumbbell', 'body only']));

    final chestBarbell = await app.training.exercises(muscle: 'chest', equipment: 'barbell');
    expect(chestBarbell.map((e) => e.name), contains('Barbell Bench Press - Medium Grip'));
    expect(chestBarbell.map((e) => e.name), isNot(contains('Dumbbell Bench Press')));
    expect(chestBarbell.map((e) => e.name), isNot(contains('Barbell Full Squat')));

    final squats = await app.training.exercises(query: 'squat', muscle: 'quadriceps', equipment: 'other');
    expect(squats.map((e) => e.name), contains('Sandbag Hug Squat'));
    await app.close();
  });

  test('a custom Exercise keeps its equipment, main muscle and other muscles', () async {
    final app = memoryApp();
    await app.training.createExercise(
        name: 'Hip Thrust',
        type: ExerciseType.weightReps,
        equipment: 'machine',
        muscle: 'glutes',
        otherMuscles: ['hamstrings', 'lower back']);
    final e = (await app.training.exercises(query: 'hip thrust', equipment: 'machine', muscle: 'glutes')).single;
    expect((e.equipment, e.primaryMuscles.single), ('machine', 'glutes'));
    expect(e.secondaryMuscles, ['hamstrings', 'lower back']);
    await app.close();
  });

  test('the library loads once and custom Exercises survive an app restart', () async {
    final dir = await Directory.systemTemp.createTemp('rep_plate');
    final file = File('${dir.path}/db.sqlite');

    final first = AppLayer(AppDatabase(NativeDatabase(file)));
    await first.training.createExercise(name: 'Tire Drag', type: ExerciseType.weightDistance);
    await first.close();

    final second = AppLayer(AppDatabase(NativeDatabase(file)));
    expect(await second.training.exercises(), hasLength(881));
    expect((await second.training.exercises(query: 'tire drag')).single.type,
        ExerciseType.weightDistance);
    await second.close();
    await dir.delete(recursive: true);
  });
}
