import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  Future<void> settle(WidgetTester t) async {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  // Semantics on, so tests find buttons by the labels a screen reader reads.
  void phoneTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (t) async {
        final handle = t.ensureSemantics();
        try {
          await body(t);
        } finally {
          handle.dispose();
        }
      });

  late AppLayer app;
  late int workoutId;

  Future<void> open(WidgetTester t, {bool previous = false, bool ranged = false}) async {
    t.view.physicalSize = const Size(
      390 * 3,
      844 * 3,
    ); // phone: 390 x 844 logical
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => t.runAsync(app.close));
    await t.runAsync(() async {
      final bench = (await app.training.exercises(
        query: 'Barbell Bench Press - Medium Grip',
      )).first;
      if (previous) {
        final old = await app.workoutLog.startWorkout();
        final e = await app.workoutLog.addExercise(old, bench.id);
        await app.workoutLog.addSet(e, weightKg: 60, reps: 8);
        await app.workoutLog.finishWorkout(old, tickAll: true);
      }
      if (ranged) {
        final r = await app.routines.create('Push');
        final item = await app.routines.addExercise(r, bench.id);
        await app.routines.addSet(item, reps: 8, maxReps: 12);
        workoutId = await app.workoutLog.startWorkout(routineId: r);
      } else {
        workoutId = await app.workoutLog.startWorkout();
        final e = await app.workoutLog.addExercise(workoutId, bench.id);
        await app.workoutLog.addSet(e);
      }
    });
    await t.pumpWidget(
      ShadApp(
        theme: appTheme(),
        home: WorkoutScreen(app: app, workoutId: workoutId),
      ),
    );
    await settle(t);
  }

  Future<WorkoutSet> only(WidgetTester t) async =>
      (await t.runAsync(() => app.workoutLog.workout(workoutId)))!
          .exercises
          .single
          .sets
          .first;

  // Fields in row order: weight, reps. Semantics labels name them for screen readers.
  Finder field(String label) {
    final set = int.parse(label.split(' ').last) - 1;
    return find
        .byType(EditableText)
        .at(set * 2 + (label.startsWith('Weight') ? 0 : 1));
  }

  phoneTest('typing a weight and reps on a phone saves them', (t) async {
    await open(t);
    await t.tap(field('Weight, set 1'));
    await t.enterText(field('Weight, set 1'), '82.5');
    await t.enterText(field('Reps, set 1'), '6');
    await settle(t);
    final s = await only(t);
    expect((s.weightKg, s.reps), (82.5, 6));
  });

  phoneTest('a Set stays editable after the screen rebuilds', (t) async {
    await open(t);
    await t.enterText(field('Weight, set 1'), '80');
    await settle(t);
    await t.runAsync(() async {
      final e = (await app.workoutLog.workout(workoutId)).exercises.single;
      await app.workoutLog.addSet(
        e.id,
      ); // rebuilds the screen from the database
    });
    await settle(t);
    await t.enterText(field('Reps, set 1'), '5');
    await t.enterText(field('Weight, set 1'), '85');
    await settle(t);
    final s = await only(t);
    expect((s.weightKg, s.reps), (85, 5));
  });

  phoneTest('the Set type chooser changes the type', (t) async {
    await open(t);
    await t.tap(find.bySemanticsLabel('Set 1. Change set type'));
    await settle(t);
    await t.tap(find.text('Warm-up'));
    await settle(t);
    expect((await only(t)).type, SetType.warmUp);
    expect(find.text('W'), findsOneWidget);
  });

  phoneTest('the tick marks a Set done and untick undoes it', (t) async {
    await open(t);
    await t.tap(find.bySemanticsLabel('Mark set 1 done'));
    await settle(t);
    expect((await only(t)).done, isTrue);
    await t.tap(find.bySemanticsLabel('Set done'));
    await settle(t);
    expect((await only(t)).done, isFalse);
  });

  phoneTest(
    'Add Set copies the previous Set; remove deletes a Set; previous session is shown',
    (t) async {
      await open(t, previous: true);
      expect(find.text('60 kg × 8'), findsOneWidget);
      await t.enterText(field('Weight, set 1'), '70');
      await t.enterText(field('Reps, set 1'), '7');
      await settle(t);
      await t.tap(find.text('+ Add Set'));
      await settle(t);
      var sets = (await t.runAsync(() => app.workoutLog.workout(workoutId)))!
          .exercises
          .single
          .sets;
      expect([for (final s in sets) (s.weightKg, s.reps)], [(70, 7), (70, 7)]);
      await t.tap(find.bySemanticsLabel('Set 2. Change set type'));
      await settle(t);
      await t.tap(find.text('Remove Set'));
      await settle(t);
      sets = (await t.runAsync(() => app.workoutLog.workout(workoutId)))!
          .exercises
          .single
          .sets;
      expect(sets, hasLength(1));
    },
  );

  phoneTest(
    'the Exercise picker picks Exercises and adds them to the Workout',
    (t) async {
      await open(t);
      await t.tap(find.text('+ Add Exercise'));
      await settle(t);
      expect(find.text('Add exercises'), findsOneWidget);
      await settle(t);
      await t.tap(find.text('90/90 Hamstring'));
      await t.tap(find.text('Air Bike'));
      await t.pump();
      expect(find.text('Add 2 exercises'), findsOneWidget);
      await t.tap(find.text('Air Bike')); // tap again to unpick
      await t.pump();
      expect(find.text('Add 1 exercise'), findsOneWidget);
      await t.tap(find.text('Add 1 exercise'));
      for (var i = 0; i < 4; i++) {
        await settle(
          t,
        ); // the add runs on the test clock, so alternate real and fake time
      }
      final w = (await t.runAsync(() => app.workoutLog.workout(workoutId)))!;
      expect(
        [for (final e in w.exercises) e.exercise.name],
        ['Barbell Bench Press - Medium Grip', '90/90 Hamstring'],
      );
    },
  );

  phoneTest('an unchecked Set from a Rep Range shows the range as a hint and saves one integer', (t) async {
    await open(t, ranged: true);
    expect(find.text('8-12'), findsOneWidget);
    await t.enterText(field('Reps, set 1'), '10');
    await settle(t);
    expect((await only(t)).reps, 10);
  });
}
