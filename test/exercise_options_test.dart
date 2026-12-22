import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime.now().subtract(const Duration(days: 3));
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Clock clock;
  late AppLayer app;
  late int bench, press, fly;

  Future<int> exercise(String name, {String muscle = 'chest', ExerciseType type = ExerciseType.weightReps}) async =>
      (await app.training.createExercise(name: name, type: type, muscle: muscle)).id;

  Future<void> setUpApp() async {
    clock = _Clock();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    bench = await exercise('Zz Bench');
    press = await exercise('Zz Press');
    fly = await exercise('Zz Fly');
  }

  Future<List<LoggedExercise>> logged(int w) async => (await app.workoutLog.workout(w)).exercises;

  group('app layer', () {
    setUp(setUpApp);
    tearDown(() => app.close());

    test('replacing an Exercise without ticked Sets keeps its place and empties its Sets', () async {
      final w = await app.workoutLog.startWorkout();
      final a = await app.workoutLog.addExercise(w, bench);
      await app.workoutLog.addSet(a, weightKg: 60, reps: 8, type: SetType.warmUp);
      await app.workoutLog.addExercise(w, fly);
      await app.workoutLog.setNote(a, 'old note');

      await app.workoutLog.replaceExercise(a, press);

      final list = await logged(w);
      expect([for (final e in list) e.exercise.id], [press, fly]);
      final s = list.first.sets.single;
      expect((s.type, s.weightKg, s.reps), (SetType.warmUp, null, null));
      expect(list.first.note, isNull);
    });

    test('replacing an Exercise keeps the ticked Sets and moves the others to the new one', () async {
      final w = await app.workoutLog.startWorkout();
      final a = await app.workoutLog.addExercise(w, bench);
      final done = await app.workoutLog.addSet(a, weightKg: 60, reps: 8);
      await app.workoutLog.addSet(a, weightKg: 60, reps: 8);
      await app.workoutLog.addExercise(w, fly);
      await app.workoutLog.tickSet(done);

      await app.workoutLog.replaceExercise(a, press);

      final list = await logged(w);
      expect([for (final e in list) e.exercise.id], [bench, press, fly]);
      expect([for (final s in list[0].sets) (s.id, s.weightKg, s.done)], [(done, 60, true)]);
      expect([for (final s in list[1].sets) (s.weightKg, s.reps, s.done)], [(null, null, false)]);
    });

    test('the rest time of an Exercise is remembered, and can be off; else the default applies', () async {
      Future<Duration?> rest(int exerciseId, {Duration? set, bool remember = true}) async {
        final w = await app.workoutLog.startWorkout();
        final e = await app.workoutLog.addExercise(w, exerciseId);
        if (set != null) await app.workoutLog.setRest(e, set, remember: remember);
        await app.workoutLog.tickSet(await app.workoutLog.addSet(e, weightKg: 1, reps: 1));
        final left = app.restTimer.remaining;
        await app.workoutLog.finishWorkout(w);
        return left;
      }

      await app.settings.save(defaultRest: const Duration(minutes: 3));
      expect(await rest(bench), const Duration(minutes: 3));
      expect(await rest(bench, set: const Duration(seconds: 30)), const Duration(seconds: 30));
      expect(await rest(bench), const Duration(seconds: 30));
      expect(await rest(press, set: Duration.zero), isNull);
      expect(await rest(press), isNull);
      // Not remembered: this Workout only.
      expect(await rest(fly, set: const Duration(minutes: 5), remember: false), const Duration(minutes: 5));
      expect(await rest(fly), const Duration(minutes: 3));
    });

    test('a rest time for one Workout only survives a restart of the app', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final first = AppLayer(db, clock: clock);
      final id = (await first.training.createExercise(name: 'Zz Row', type: ExerciseType.weightReps, muscle: 'back')).id;
      final w = await first.workoutLog.startWorkout();
      final e = await first.workoutLog.addExercise(w, id);
      await first.workoutLog.setRest(e, const Duration(minutes: 5), remember: false);

      final restarted = AppLayer(db, clock: clock);
      addTearDown(restarted.close);
      final logged = (await restarted.workoutLog.workout(w)).exercises.single;
      expect((logged.rest, logged.exercise.restSeconds), (const Duration(minutes: 5), null));
      await restarted.workoutLog.tickSet(await restarted.workoutLog.addSet(e));
      expect(restarted.restTimer.remaining, const Duration(minutes: 5));
    });

    test('a new rest time restarts the running timer of that Exercise only', () async {
      final w = await app.workoutLog.startWorkout();
      final a = await app.workoutLog.addExercise(w, bench);
      final b = await app.workoutLog.addExercise(w, press);
      await app.workoutLog.tickSet(await app.workoutLog.addSet(a));
      await app.workoutLog.setRest(b, const Duration(seconds: 30));
      expect(app.restTimer.remaining, const Duration(seconds: 90));
      await app.workoutLog.setRest(a, const Duration(seconds: 60));
      expect(app.restTimer.remaining, const Duration(seconds: 60));
    });

    test('a note belongs to one Workout; the hint is from the latest finished Workout that has one', () async {
      Future<int> past(String? note) async {
        final w = await app.workoutLog.startWorkout();
        final e = await app.workoutLog.addExercise(w, bench);
        await app.workoutLog.setNote(e, note);
        await app.workoutLog.finishWorkout(w);
        clock.time = clock.time.add(const Duration(days: 1));
        return w;
      }

      final first = await past('grip wide');
      await past('  elbows in ');
      await past(null);

      final w = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(w, bench);
      var now = (await logged(w)).single;
      expect((now.note, now.noteHint), (null, 'elbows in'));
      await app.workoutLog.setNote(e, 'slow');
      expect((await logged(w)).single.note, 'slow');
      expect((await logged(first)).single.note, 'grip wide');
      await app.workoutLog.setNote(e, ' ');
      expect((await logged(w)).single.note, isNull);

      await app.workoutLog.setNote(e, 'kept');
      await app.workoutLog.setRest(e, const Duration(seconds: 30));
      final json = await app.backup.export();
      await app.workoutLog.deleteWorkout(w);
      await app.backup.import(json);
      now = (await logged(w)).single;
      expect((now.note, now.rest), ('kept', const Duration(seconds: 30)));
    });
  });

  group('screens', () {
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 3; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }
    }

    Future<int> open(WidgetTester t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      late int w;
      await t.runAsync(() async {
        await setUpApp();
        final old = await app.workoutLog.startWorkout();
        await app.workoutLog.setNote(await app.workoutLog.addExercise(old, bench), 'pause at chest');
        await app.workoutLog.finishWorkout(old);
        w = await app.workoutLog.startWorkout();
        await app.workoutLog.addSet(await app.workoutLog.addExercise(w, bench), weightKg: 60, reps: 8);
        await app.workoutLog.addExercise(w, fly);
      });
      addTearDown(() => t.runAsync(app.close));
      await t.pumpWidget(ShadApp(theme: appTheme(), home: WorkoutScreen(app: app, workoutId: w)));
      await settle(t);
      return w;
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.tap(f);
      await settle(t);
    }

    Future<List<LoggedExercise>> saved(WidgetTester t, int w) async => (await t.runAsync(() => logged(w)))!;

    Future<void> options(WidgetTester t) => tap(t, find.byWidgetPredicate((w) => w is AppIconButton && w.tooltip == 'Zz Bench options'));

    testWidgets('replace suggests Exercises for the same muscle', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      await t.runAsync(() => exercise('Zz Squat', muscle: 'quadriceps'));
      await options(t);
      await tap(t, find.text('Replace exercise'));
      expect(find.textContaining('Ticked sets are kept.', findRichText: true), findsOneWidget);
      expect(find.text('Same muscle'), findsOneWidget);
      await t.enterText(find.byType(EditableText).first, 'Zz');
      await settle(t);
      expect(find.text('Zz Squat'), findsOneWidget); // a search looks in all Exercises
      await t.enterText(find.byType(EditableText).first, '');
      await settle(t);
      expect(find.text('Zz Squat'), findsNothing);
      await t.enterText(find.byType(EditableText).first, 'Zz Press');
      await settle(t);
      await tap(t, find.text('Zz Press').last);
      await tap(t, find.text('Replace'));
      expect([for (final e in await saved(t, w)) e.exercise.id], [press, fly]);
      handle.dispose();
    });

    /// Whether the corners of a row are cut round: (top, bottom).
    (bool, bool) rounded(WidgetTester t, String name) {
      final clip = find.ancestor(of: find.text(name).last, matching: find.byType(ClipRRect));
      if (clip.evaluate().isEmpty) return (false, false);
      final r = t.widget<ClipRRect>(clip.first).borderRadius as BorderRadius;
      return (r.topLeft.x == AppRadius.card, r.bottomLeft.x == AppRadius.card);
    }

    testWidgets('the Replace list has round corners, and its picked row has the mark of the other sheets', (t) async {
      await open(t);
      await options(t);
      await tap(t, find.text('Replace exercise'));
      await t.enterText(find.byType(EditableText).first, 'Zz');
      await settle(t);
      expect((rounded(t, 'Zz Fly'), rounded(t, 'Zz Press')), ((true, false), (false, true)));
      final check = find.byIcon(LucideIcons.check).hitTestable();
      expect(check, findsOneWidget);
      expect(t.getRect(check).center.dy, closeTo(t.getRect(find.text('Zz Fly').last).center.dy, 16));
      await tap(t, find.text('Zz Press').last);
      expect(t.getRect(check).center.dy, closeTo(t.getRect(find.text('Zz Press').last).center.dy, 16));
    });

    testWidgets('the Reorder list has round corners', (t) async {
      await open(t);
      await options(t);
      await tap(t, find.text('Reorder exercises'));
      expect((rounded(t, 'Zz Bench'), rounded(t, 'Zz Fly')), ((true, false), (false, true)));
    });

    testWidgets('the rest time sheet saves the picked time for the Exercise', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      await options(t);
      await tap(t, find.text('Rest Timer'));
      for (final label in ['Off', '30s', '1:00', '1:30', '2:00', '2:30', '3:00', '5:00']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('Use for every Zz Bench'), findsOneWidget);
      await tap(t, find.text('2:30'));
      await tap(t, find.text('Done'));
      expect((await saved(t, w)).first.exercise.restSeconds, 150);
      expect(find.text('Rest Timer: 2:30'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the Custom row saves 1:45 and refuses 0:00 and a bad time', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      await options(t);
      await tap(t, find.text('Rest Timer'));
      for (final bad in ['0:00', '90']) {
        await t.enterText(find.descendant(of: find.byKey(const ValueKey('rest-custom')), matching: find.byType(EditableText)), bad);
        await tap(t, find.text('Done'));
        expect(find.text('Enter a time such as 1:45, above 0:00'), findsOneWidget);
      }
      await t.enterText(find.descendant(of: find.byKey(const ValueKey('rest-custom')), matching: find.byType(EditableText)), '1:45');
      await tap(t, find.text('Done'));
      expect((await saved(t, w)).first.exercise.restSeconds, 105);
      expect(find.text('Rest Timer: 1:45'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the "Use for every" switch stays off for a time of this Workout only', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      await options(t);
      await tap(t, find.text('Rest Timer'));
      await tap(t, find.byType(ShadSwitch));
      await tap(t, find.text('2:30'));
      await tap(t, find.text('Done'));
      await options(t);
      await tap(t, find.text('Rest Timer'));
      expect(t.widget<ShadSwitch>(find.byType(ShadSwitch)).value, false);
      await tap(t, find.text('Done'));
      final first = (await saved(t, w)).first;
      expect((first.rest, first.exercise.restSeconds), (const Duration(seconds: 150), null));
      handle.dispose();
    });

    testWidgets('a note shows the hint from last time, then what the user types', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      expect(find.text('pause at chest'), findsOneWidget);
      await options(t);
      await tap(t, find.text('Add a note'));
      await t.enterText(find.byType(EditableText).last, 'touch and go');
      await tap(t, find.text('Save'));
      expect((await saved(t, w)).first.note, 'touch and go');
      expect(find.text('pause at chest'), findsNothing);
      expect(find.text('touch and go'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('reorder moves an Exercise, and remove takes it out', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      await options(t);
      await tap(t, find.text('Reorder exercises'));
      final grip = find.byIcon(LucideIcons.gripVertical).first;
      final gesture = await t.startGesture(t.getCenter(grip));
      await t.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(0, 40));
      await t.pump(const Duration(milliseconds: 100));
      await gesture.moveBy(const Offset(0, 60));
      await t.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await settle(t);
      expect([for (final e in await saved(t, w)) e.exercise.id], [fly, bench]);
      await tap(t, find.bySemanticsLabel('Back'));
      await options(t);
      await tap(t, find.text('Remove exercise'));
      expect([for (final e in await saved(t, w)) e.exercise.id], [fly]);
      handle.dispose();
    });
  });
}
