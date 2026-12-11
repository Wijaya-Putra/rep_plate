import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/routines_screen.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:rep_plate/screens/workout_tab.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  Future<void> settle(WidgetTester t) async {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  Future<AppLayer> open(
    WidgetTester t,
    Widget Function(AppLayer) home, {
    bool routine = false,
  }) async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => t.runAsync(app.close));
    if (routine) {
      await t.runAsync(() async {
        final id = await app.routines.create('Push Day');
        final bench = (await app.training.exercises(
          query: 'Barbell Bench Press - Medium Grip',
        )).first;
        final e = await app.routines.addExercise(id, bench.id);
        await app.routines.addSet(
          e,
          type: SetType.warmUp,
          weightKg: 40,
          reps: 10,
        );
        await app.routines.addSet(e, weightKg: 80, reps: 5);
        await app.routines.addSet(e, weightKg: 80, reps: 4);
      });
    }
    await t.pumpWidget(ShadApp(home: home(app)));
    await settle(t);
    return app;
  }

  testWidgets(
    'with no Routines it shows the empty state and the start buttons',
    (t) async {
      await open(t, (a) => WorkoutTab(app: a));
      expect(find.text('Start Empty Workout'), findsOneWidget);
      expect(find.text('Create your first Routine'), findsOneWidget);
      expect(find.text('Browse exercises'), findsOneWidget);
      expect(find.text('No Routines yet'), findsOneWidget);
    },
  );

  testWidgets('Start Empty Workout opens the Workout screen', (t) async {
    await open(t, (a) => WorkoutTab(app: a));
    await t.tap(find.text('Start Empty Workout'));
    await settle(t);
    expect(find.byType(WorkoutScreen), findsOneWidget);
  });

  testWidgets(
    'a Routine card lists Exercises; Start Routine opens the Workout screen',
    (t) async {
      final app = await open(t, (a) => WorkoutTab(app: a), routine: true);
      expect(find.text('Push Day'), findsOneWidget);
      expect(find.textContaining('Barbell Bench Press'), findsOneWidget);
      expect(find.text('No Routines yet'), findsNothing);
      await t.tap(find.text('Start Routine'));
      await settle(t);
      expect(find.byType(WorkoutScreen), findsOneWidget);
      final w = (await t.runAsync(() => app.workoutLog.activeWorkout()))!;
      expect(w.exercises.single.sets, hasLength(3));
    },
  );

  testWidgets('Create your first Routine creates a Routine from a name', (
    t,
  ) async {
    final app = await open(t, (a) => WorkoutTab(app: a));
    await t.tap(find.text('Create your first Routine'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'Legs');
    await t.tap(find.text('Save'));
    await settle(t);
    expect((await t.runAsync(() => app.routines.all()))!.map((r) => r.name), [
      'Legs',
    ]);
  });

  testWidgets(
    'with Routines the tab shows New Routine, Exercises and the count',
    (t) async {
      await open(t, (a) => WorkoutTab(app: a), routine: true);
      expect(find.text('New Routine'), findsOneWidget);
      expect(find.text('Exercises'), findsOneWidget);
      expect(find.text('My Routines (1)'), findsOneWidget);
    },
  );

  testWidgets(
    'Routine detail shows totals and target Sets; Edit opens the editor',
    (t) async {
      await open(t, (a) => WorkoutTab(app: a), routine: true);
      await t.tap(find.text('Push Day'));
      await settle(t);
      // Working Sets only: the warm-up is left out of the volume.
      expect(find.text('720 kg'), findsOneWidget);
      expect(find.text('3'), findsNWidgets(2)); // 3 Sets; "1 Exercise" shows 1
      expect(find.text('80 kg'), findsNWidgets(2));
      expect(find.text('40 kg'), findsOneWidget);
      await t.tap(find.text('Edit'));
      await settle(t);
      expect(find.byType(RoutineScreen), findsOneWidget);
    },
  );

  testWidgets('Routine editor edits a target Set reps in place', (t) async {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final app = await open(t, (a) => FutureBuilder<int>(
        future: a.routines.all().then((r) => r.first.id),
        builder: (c, s) => s.data == null ? const SizedBox() : RoutineScreen(app: a, routineId: s.data!)),
        routine: true);
    await t.enterText(find.byType(EditableText).at(1), '12');
    await settle(t);
    final sets = (await t.runAsync(() => app.routines.all()))!.first.exercises.single.sets;
    expect(sets.first.reps, 12);
  });

  testWidgets('New Routine asks a name, then opens the editor', (t) async {
    final app = await open(t, (a) => WorkoutTab(app: a));
    await t.tap(find.text('Create your first Routine'));
    await settle(t);
    await t.enterText(find.byType(EditableText).last, 'Pull Day');
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.byType(RoutineScreen), findsOneWidget);
    expect((await t.runAsync(() => app.routines.all()))!.single.name, 'Pull Day');
  });
}
