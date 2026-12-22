import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/exercise_detail_screen.dart';
import 'package:rep_plate/screens/history_screens.dart';
import 'package:rep_plate/screens/routines_screen.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:rep_plate/screens/workout_tab.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 8, 18);
  @override
  DateTime now() => time;
}

const _message = 'Enter a time such as 1:45';

/// The time of a Set shows and is typed as m:ss on every screen (#129).
void main() {
  late AppLayer app;
  late _Clock clock;
  setUp(() {
    clock = _Clock();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
  });
  tearDown(() => app.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> show(WidgetTester t, Widget page, {Size size = const Size(400, 1800), double scale = 1}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(ShadApp(theme: appTheme(), home: page, builder: appBuilder));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await settle(t);
  }

  Future<void> leaveField(WidgetTester t) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(t);
  }

  /// Lets a message and the timers of a screen end.
  Future<void> close(WidgetTester t) async {
    await t.pump(const Duration(seconds: 6));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  Future<Exercise> exercise(WidgetTester t, [ExerciseType type = ExerciseType.duration, String name = 'Timed Test']) async =>
      (await t.runAsync(() => app.training.createExercise(name: name, type: type)))!;

  /// A Workout on 8 Dec with one Set of [e]; it takes 52 minutes and 30 seconds unless [running].
  Future<int> workout(WidgetTester t, Exercise e,
          {int? seconds = 100, double? kg, double? km, bool running = false}) async =>
      (await t.runAsync(() async {
        final w = await app.workoutLog.startWorkout();
        final item = await app.workoutLog.addExercise(w, e.id);
        await app.workoutLog.addSet(item, durationSeconds: seconds, weightKg: kg, distanceKm: km);
        if (!running) {
          clock.time = clock.time.add(const Duration(minutes: 52, seconds: 30));
          await app.workoutLog.finishWorkout(w, tickAll: true);
          clock.time = clock.time.add(const Duration(days: 1));
        }
        return w;
      }))!;

  Future<int> routine(WidgetTester t, Exercise e, {int? seconds = 100}) async => (await t.runAsync(() async {
        final r = await app.routines.create('Core');
        await app.routines.addSet(await app.routines.addExercise(r, e.id), durationSeconds: seconds);
        return r;
      }))!;

  Future<List<WorkoutSet>> sets(WidgetTester t, int w) async =>
      (await t.runAsync(() => app.workoutLog.workout(w)))!.exercises.single.sets;

  Future<List<int?>> seconds(WidgetTester t, int w) async => [for (final s in await sets(t, w)) s.durationSeconds];

  Future<List<int?>> targets(WidgetTester t, int r) async => [
        for (final s in (await t.runAsync(() => app.routines.routine(r)))!.exercises.single.sets) s.durationSeconds,
      ];

  group('a Set of 100 seconds shows 1:40', () {
    testWidgets('in the active Workout, as the value and as the previous value', (t) async {
      final e = await exercise(t);
      await workout(t, e);
      final w = await workout(t, e, seconds: null, running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w));
      expect(find.text('TIME'), findsOneWidget);
      expect(find.text('1:40'), findsNWidgets(2)); // the previous column and the hint in the field
      await t.enterText(find.byType(EditableText), '1:40');
      await settle(t);
      expect(find.text('1:40'), findsNWidgets(2));
      await close(t);
    });

    testWidgets('in the Routine and its editor', (t) async {
      final r = await routine(t, await exercise(t));
      await show(t, RoutineDetailScreen(app: app, routineId: r));
      expect(find.text('1:40'), findsOneWidget);
      await show(t, RoutineScreen(app: app, routineId: r));
      expect(find.text('TIME'), findsOneWidget);
      expect(find.text('1:40'), findsOneWidget);
    });

    testWidgets('in the history, the Exercise and Edit workout', (t) async {
      final e = await exercise(t);
      final w = await workout(t, e);
      await show(t, WorkoutDetailScreen(app: app, workoutId: w));
      expect(find.text('1:40'), findsOneWidget);
      await show(t, ExerciseDetailScreen(app: app, exercise: e));
      expect(find.text('1:40'), findsNWidgets(2)); // the best Set and the session
      await tap(t, find.text('Records'));
      expect(find.text('1:40'), findsOneWidget);
      await show(t, EditWorkoutScreen(app: app, workoutId: w));
      expect(find.text('1:40'), findsOneWidget);
      expect(find.text('52:30'), findsOneWidget);
    });

    testWidgets('next to a distance or a weight', (t) async {
      final run = await exercise(t, ExerciseType.distanceDuration);
      final w = await workout(t, run, km: 5);
      final carry = await exercise(t, ExerciseType.weightDuration, 'Carry Test');
      final c = await workout(t, carry, kg: 20);
      await show(t, ExerciseDetailScreen(app: app, exercise: run));
      expect(find.text('5 km × 1:40'), findsWidgets);
      await show(t, WorkoutDetailScreen(app: app, workoutId: w));
      expect(find.text('1:40×5 km'), findsOneWidget);
      await show(t, WorkoutDetailScreen(app: app, workoutId: c));
      expect(find.text('20×1:40'), findsOneWidget);
    });
  });

  group('the active Workout', () {
    testWidgets('stores a typed 1:40 as 100 seconds; the keyboard has a colon', (t) async {
      final w = await workout(t, await exercise(t), seconds: null, running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w));
      expect(t.widget<EditableText>(find.byType(EditableText)).keyboardType, TextInputType.datetime);
      await t.enterText(find.byType(EditableText), '1:40');
      await settle(t);
      expect(await seconds(t, w), [100]);
      await close(t);
    });

    testWidgets('keeps the stored time while the text is half typed, and shows no message yet', (t) async {
      final w = await workout(t, await exercise(t), running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w));
      for (final text in ['1:4', '1:', '1', '', '2', '2:', '2:0']) {
        await t.enterText(find.byType(EditableText), text);
        await settle(t);
        expect(await seconds(t, w), [text.isEmpty ? null : 100], reason: text);
        expect(find.text(_message), findsNothing, reason: text);
      }
      await t.enterText(find.byType(EditableText), '2:05');
      await settle(t);
      expect(await seconds(t, w), [125]);
      await leaveField(t);
      expect(find.text(_message), findsNothing);
      await close(t);
    });

    testWidgets('shows a message for a bad time when the user leaves the field, and keeps the stored time', (t) async {
      final w = await workout(t, await exercise(t), running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w));
      await t.showKeyboard(find.byType(EditableText));
      await t.enterText(find.byType(EditableText), '90');
      await leaveField(t);
      expect(find.text(_message), findsOneWidget);
      expect(await seconds(t, w), [100]);
      await close(t);
    });

    testWidgets('an empty field means no time, also after the user comes back to it', (t) async {
      final w = await workout(t, await exercise(t), running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w));
      await t.enterText(find.byType(EditableText), '');
      await leaveField(t);
      expect(find.text(_message), findsNothing);
      expect(await seconds(t, w), [null]);
      await t.enterText(find.byType(EditableText), '3');
      await settle(t);
      expect(await seconds(t, w), [null]);
      await close(t);
    });

    testWidgets('a distance edit next to a half-typed time saves the distance and keeps the time', (t) async {
      final w = await workout(t, await exercise(t, ExerciseType.distanceDuration), km: 5, running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w));
      await t.enterText(find.byType(EditableText).first, '1:');
      await t.enterText(find.byType(EditableText).last, '5,5');
      await settle(t);
      final s = (await sets(t, w)).single;
      expect((s.durationSeconds, s.distanceKm), (100, 5.5));
      await close(t);
    });

    testWidgets('a time fits its field on a small phone with large text', (t) async {
      await t.runAsync(() => (FontLoader('Inter')
            ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync()))))
          .load());
      final e = await exercise(t, ExerciseType.weightDuration);
      await workout(t, e, seconds: 3600, kg: 20);
      final w = await workout(t, e, seconds: 3600, kg: 20, running: true);
      await show(t, WorkoutScreen(app: app, workoutId: w), size: const Size(320, 568), scale: 2);
      final field = find.byType(EditableText).last;
      final position = Scrollable.of(t.element(find.descendant(of: field, matching: find.byType(CompositedTransformTarget)).first)).position;
      expect(position.maxScrollExtent, 0);
      await close(t);
    });
  });

  group('the Routine editor', () {
    testWidgets('stores a typed 1:40 as 100 seconds, also in a copied Set', (t) async {
      final r = await routine(t, await exercise(t), seconds: null);
      await show(t, RoutineScreen(app: app, routineId: r));
      await t.enterText(find.byType(EditableText).last, '1:40');
      await tap(t, find.text('+ Add Set'));
      await tap(t, find.text('Save'));
      expect(await targets(t, r), [100, 100]);
    });

    testWidgets('a bad time shows a message and blocks Save; an empty one means no time', (t) async {
      final r = await routine(t, await exercise(t));
      await show(t, RoutineScreen(app: app, routineId: r));
      await t.enterText(find.byType(EditableText).last, '90');
      await tap(t, find.text('Save'));
      expect(find.text(_message), findsOneWidget);
      expect(find.byType(RoutineScreen), findsOneWidget);
      expect(await targets(t, r), [100]);
      await t.enterText(find.byType(EditableText).last, '');
      await tap(t, find.text('Save'));
      expect(await targets(t, r), [null]);
      await close(t);
    });
  });

  group('Edit workout', () {
    testWidgets('stores a typed 1:40 as 100 seconds, also in a copied Set, and keeps an unchanged duration', (t) async {
      final w = await workout(t, await exercise(t), seconds: 60);
      await show(t, EditWorkoutScreen(app: app, workoutId: w));
      await t.enterText(find.byType(EditableText).at(2), '1:40'); // after Name and Duration
      await tap(t, find.text('+ Add Set'));
      await tap(t, find.text('Save'));
      expect(await seconds(t, w), [100, 100]);
      expect((await t.runAsync(() => app.workoutLog.workout(w)))!.duration, const Duration(minutes: 52, seconds: 30));
    });

    testWidgets('a bad time of a Set shows a message and stores nothing', (t) async {
      final w = await workout(t, await exercise(t));
      await show(t, EditWorkoutScreen(app: app, workoutId: w));
      await t.enterText(find.byType(EditableText).at(2), '1:');
      await tap(t, find.text('Save'));
      expect(find.text(_message), findsOneWidget);
      expect(find.byType(EditWorkoutScreen), findsOneWidget);
      expect(await seconds(t, w), [100]);
      await close(t);
    });

    testWidgets('the duration is typed as m:ss; bad text shows a message and stores nothing', (t) async {
      final w = await workout(t, await exercise(t));
      Future<Duration?> stored() async => (await t.runAsync(() => app.workoutLog.workout(w)))!.duration;
      await show(t, EditWorkoutScreen(app: app, workoutId: w));
      await t.enterText(find.byType(EditableText).at(1), '45');
      await tap(t, find.text('Save'));
      expect(find.text('Enter the duration as m:ss, such as 52:30'), findsOneWidget);
      expect(await stored(), const Duration(minutes: 52, seconds: 30));
      await t.enterText(find.byType(EditableText).at(1), '61:05');
      await tap(t, find.text('Save'));
      expect(await stored(), const Duration(minutes: 61, seconds: 5));
      await close(t);
    });

    testWidgets('a stored time of zero does not block Save', (t) async {
      final w = await workout(t, await exercise(t), seconds: 0);
      await show(t, EditWorkoutScreen(app: app, workoutId: w));
      await tap(t, find.text('Save'));
      expect(await seconds(t, w), [0]);
    });
  });
}
