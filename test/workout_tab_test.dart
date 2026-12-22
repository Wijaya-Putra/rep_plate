import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/routines_screen.dart';
import 'package:rep_plate/screens/ui.dart';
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
      expect(find.text('Create your first routine'), findsOneWidget);
      expect(find.text('Browse exercises'), findsOneWidget);
      expect(find.text('No routines yet'), findsOneWidget);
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
      expect(find.text('No routines yet'), findsNothing);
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
    await t.tap(find.text('Create your first routine'));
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

  /// Opens the options of Push Day and taps [option].
  Future<void> choose(WidgetTester t, String option) async {
    await t.tap(find.byIcon(LucideIcons.ellipsis));
    await settle(t);
    await t.tap(find.text(option));
    await settle(t);
  }

  Future<List<Routine>> routines(WidgetTester t, AppLayer app) async =>
      (await t.runAsync(() => app.routines.all()))!;

  void tallScreen(WidgetTester t) {
    t.view.physicalSize = const Size(800, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('Routine options duplicate and rename; delete asks first', (t) async {
    final app = await open(t, (a) => WorkoutTab(app: a), routine: true);
    await t.tap(find.byIcon(LucideIcons.ellipsis));
    await settle(t);
    expect(find.text('1 exercise · 3 sets'), findsOneWidget);
    await t.tap(find.text('Duplicate'));
    await settle(t);
    expect((await routines(t, app)).map((r) => r.name), ['Push Day', 'Push Day copy']);

    await t.tap(find.byIcon(LucideIcons.ellipsis).first);
    await settle(t);
    await t.tap(find.text('Rename'));
    await settle(t);
    await t.enterText(find.byType(EditableText), 'Chest');
    await t.tap(find.text('Save'));
    await settle(t);
    expect((await routines(t, app)).map((r) => r.name), ['Chest', 'Push Day copy']);

    await t.tap(find.byIcon(LucideIcons.ellipsis).first);
    await settle(t);
    await t.tap(find.text('Delete Routine'));
    await settle(t);
    expect(find.text('Delete Chest?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await settle(t);
    expect(await routines(t, app), hasLength(2));
    await t.tap(find.byIcon(LucideIcons.ellipsis).first);
    await settle(t);
    await t.tap(find.text('Delete Routine'));
    await settle(t);
    await t.tap(find.text('Delete Routine'));
    await settle(t);
    expect((await routines(t, app)).map((r) => r.name), ['Push Day copy']);
  });

  testWidgets('the Routine editor stores name, Sets and rest time on Save only', (t) async {
    tallScreen(t);
    final app = await open(t, (a) => WorkoutTab(app: a), routine: true);

    Future<void> change() async {
      await choose(t, 'Edit Routine');
      // Fields: name, then weight and reps of each Set.
      await t.enterText(find.byType(EditableText).at(0), 'Chest');
      await t.enterText(find.byType(EditableText).at(2), '12');
      await t.tap(find.byIcon(LucideIcons.x).last);
      await t.pump();
      await t.tap(find.textContaining('Rest Timer:'));
      await settle(t);
      await t.tap(find.text('3:00'));
      await t.tap(find.text('Done'));
      await settle(t);
      expect(find.text('Rest Timer: 3:00'), findsOneWidget);
    }

    Future<List<Object?>> stored() async {
      final r = (await routines(t, app)).single;
      final e = r.exercises.single;
      return [r.name, e.exercise.restSeconds, [for (final s in e.sets) s.reps]];
    }

    await change();
    await t.tap(find.byIcon(LucideIcons.x).first); // Close
    await settle(t);
    expect(find.byType(RoutineScreen), findsNothing);
    expect(await stored(), ['Push Day', null, [10, 5, 4]]);

    await change();
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.byType(RoutineScreen), findsNothing);
    expect(await stored(), ['Chest', 180, [12, 5]]);
  });

  testWidgets('a Routine shows the dumbbell by default; the picked icon is saved and shows in the list', (t) async {
    tallScreen(t);
    final app = await open(t, (a) => WorkoutTab(app: a), routine: true);
    expect(find.byIcon(LucideIcons.dumbbell), findsNWidgets(2));

    await choose(t, 'Edit Routine');
    await t.tap(find.byKey(const ValueKey('routine-icon-button')));
    await settle(t);
    for (final i in RoutineIcon.values) {
      expect(find.byKey(ValueKey('routine-icon-${i.name}')), findsOneWidget);
    }
    await t.tap(find.byKey(const ValueKey('routine-icon-flame')));
    await settle(t);
    await t.tap(find.text('Save'));
    await settle(t);

    expect(find.byIcon(LucideIcons.flame), findsOneWidget);
    expect((await routines(t, app)).single.icon, RoutineIcon.flame);
  });

  testWidgets('Reps start as a single number; Range adds Min and Max, and a Max below Min blocks Save', (t) async {
    tallScreen(t);
    final app = await open(t, (a) => WorkoutTab(app: a), routine: true);
    await choose(t, 'Edit Routine');
    expect(find.text('REPS'), findsOneWidget);
    expect(find.text('MAX REPS'), findsNothing);
    expect(find.text('Reps: Single number'), findsOneWidget);
    await t.tap(find.text('Reps: Single number'));
    await t.pump();
    expect(find.text('MIN REPS'), findsOneWidget);
    expect(find.text('MAX REPS'), findsOneWidget);
    expect(find.text('Reps: Range'), findsOneWidget);
    expect(find.text('Max reps must be at least Min reps.'), findsNothing);
    await t.enterText(find.byType(EditableText).at(3), '3'); // Max of the first Set; its Min is 10
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.text('Max reps must be at least Min reps.'), findsOneWidget);
    expect(find.byType(RoutineScreen), findsOneWidget);

    // Back to a single number: the Max is dropped and Save works.
    await t.tap(find.text('Reps: Range'));
    await t.pump();
    expect(find.text('MAX REPS'), findsNothing);
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.byType(RoutineScreen), findsNothing);
    final sets = (await t.runAsync(() => app.routines.all()))!.single.exercises.single.sets;
    expect([for (final s in sets) s.maxReps], [null, null, null]);
  });

  testWidgets('dragging the handle reorders the Exercises of a Routine on Save', (t) async {
    tallScreen(t);
    final app = await open(t, (a) => WorkoutTab(app: a), routine: true);
    await t.runAsync(() async {
      final id = (await app.routines.all()).single.id;
      await app.routines.addExercise(id, (await app.training.exercises(query: 'Plank')).first.id);
    });
    await settle(t);
    await choose(t, 'Edit Routine');

    final drag = await t.startGesture(t.getCenter(find.byIcon(LucideIcons.gripVertical).last));
    await t.pump(const Duration(milliseconds: 100));
    await drag.moveBy(const Offset(0, -20));
    await t.pump();
    await drag.moveBy(const Offset(0, -500));
    await t.pump(const Duration(milliseconds: 300));
    await drag.up();
    await settle(t);
    await t.tap(find.text('Save'));
    await settle(t);
    expect((await routines(t, app)).single.exercises.map((e) => e.exercise.name),
        ['Plank', 'Barbell Bench Press - Medium Grip']);
  });

  testWidgets('New Routine asks a name, then opens the editor', (t) async {
    final app = await open(t, (a) => WorkoutTab(app: a));
    await t.tap(find.text('Create your first routine'));
    await settle(t);
    await t.enterText(find.byType(EditableText).last, 'Pull Day');
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.byType(RoutineScreen), findsOneWidget);
    expect((await t.runAsync(() => app.routines.all()))!.single.name, 'Pull Day');
  });

  testWidgets('New Routine closed without Save leaves no Routine', (t) async {
    final app = await open(t, (a) => WorkoutTab(app: a));
    await t.tap(find.text('Create your first routine'));
    await settle(t);
    await t.enterText(find.byType(EditableText).last, 'Pull Day');
    await t.tap(find.text('Save'));
    await settle(t);
    await t.tap(find.byWidgetPredicate((w) => w is AppIconButton && w.tooltip == 'Close'));
    await settle(t);
    expect(find.byType(RoutineScreen), findsNothing);
    expect(await t.runAsync(() => app.routines.all()), isEmpty);
  });

  testWidgets('Routines and History tabs: Routines is the default, History lists past Workouts', (t) async {
    final app = await open(t, (a) => WorkoutTab(app: a), routine: true);
    await t.runAsync(() async {
      final w = await app.workoutLog.startWorkout();
      await app.workoutLog.renameWorkout(w, 'Legs day');
      await app.workoutLog.finishWorkout(w);
    });
    expect(find.text('Routines'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Start Empty Workout'), findsOneWidget);
    expect(find.text('Legs day'), findsNothing);

    await t.tap(find.text('History'));
    await settle(t);
    expect(find.text('Legs day'), findsOneWidget);
    expect(find.text('Start Empty Workout'), findsNothing);

    await t.tap(find.text('Routines'));
    await settle(t);
    expect(find.text('Start Empty Workout'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
  });

  testWidgets('the tabs start at the left and their rule is as wide as the screen', (t) async {
    await open(t, (a) => WorkoutTab(app: a));
    expect(t.getRect(find.text('Routines')).left, 16);
    final tabs = t.getRect(find.byType(AppUnderlineTabs<bool>));
    expect((tabs.left, tabs.right), (0, 800));
    final rule = find.descendant(of: find.byType(AppUnderlineTabs<bool>), matching: find.byType(DecoratedBox)).first;
    expect(t.getSize(rule).width, 800);
  });

  testWidgets('a Routine without Exercises says so on its card', (t) async {
    final app = await open(t, (a) => WorkoutTab(app: a));
    await t.runAsync(() => app.routines.create('Core'));
    await settle(t);
    expect(find.text('No exercises yet'), findsOneWidget);
  });

  testWidgets('Routine detail shows a Rep Range, – for no value, and Volume by the rule of the history', (t) async {
    final app = await open(t, (a) => const SizedBox());
    final id = (await t.runAsync(() async {
      final id = await app.routines.create('Pull');
      final row = await app.training.createExercise(name: 'My row', type: ExerciseType.weightReps);
      final item = await app.routines.addExercise(id, row.id);
      await app.routines.addSet(item, weightKg: 50, reps: 12, maxReps: 15);
      await app.routines.addSet(item, reps: 8, maxReps: 8);
      final dip = await app.training.createExercise(name: 'My dip', type: ExerciseType.assistedBodyweight);
      await app.routines.addSet(await app.routines.addExercise(id, dip.id), weightKg: 20, reps: 10);
      return id;
    }))!;
    await t.pumpWidget(ShadApp(home: RoutineDetailScreen(app: app, routineId: id)));
    await settle(t);
    expect(find.text('12-15 reps'), findsOneWidget);
    expect(find.text('8 reps'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
    expect(find.text('600 kg'), findsOneWidget); // 50 × 12; assistance is not Volume
  });

  testWidgets('names and icons of a Routine line up with the content below them', (t) async {
    await open(t, (a) => WorkoutTab(app: a), routine: true);
    expect(t.getRect(find.byType(AppIconChip)).left, t.getRect(find.textContaining('Barbell Bench')).left);
    await t.tap(find.text('Push Day'));
    await settle(t);
    expect(t.getRect(find.textContaining('Barbell Bench')).left, t.getRect(find.text('SET')).left);
  });

  testWidgets('the Rep Range message goes when a value changes', (t) async {
    tallScreen(t);
    await open(t, (a) => WorkoutTab(app: a), routine: true);
    await choose(t, 'Edit Routine');
    await t.tap(find.text('Reps: Single number'));
    await t.pump();
    await t.enterText(find.byType(EditableText).at(3), '3'); // Max of the first Set; its Min is 10
    await t.tap(find.text('Save'));
    await settle(t);
    expect(find.text('Max reps must be at least Min reps.'), findsOneWidget);
    await t.enterText(find.byType(EditableText).at(3), '12');
    await t.pump();
    expect(find.text('Max reps must be at least Min reps.'), findsNothing);
  });
}
