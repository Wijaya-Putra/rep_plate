import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  late int bench, press, fly;

  Future<int> exercise(String name) async =>
      (await app.training.createExercise(name: name, type: ExerciseType.weightReps)).id;

  Future<void> setUpApp() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    bench = await exercise('Zz Bench');
    press = await exercise('Zz Press');
    fly = await exercise('Zz Fly');
  }

  Future<List<LoggedExercise>> logged(int w) async => (await app.workoutLog.workout(w)).exercises;

  group('app layer', () {
    late int w, a, b, c;
    setUp(() async {
      await setUpApp();
      w = await app.workoutLog.startWorkout();
      a = await app.workoutLog.addExercise(w, bench);
      b = await app.workoutLog.addExercise(w, press);
      c = await app.workoutLog.addExercise(w, fly);
    });
    tearDown(() => app.close());

    Future<List<(int, int?)>> groups() async => [for (final e in await logged(w)) (e.id, e.supersetGroup)];

    test('linking puts the Exercises next to each other in one Superset, which can grow', () async {
      await app.workoutLog.linkSuperset(a, c);
      expect(await groups(), [(a, 1), (c, 1), (b, null)]);
      await app.workoutLog.linkSuperset(b, a);
      expect(await groups(), [(a, 1), (c, 1), (b, 1)]);
    });

    test('the rest timer starts only after a Set of the last Exercise of a Superset', () async {
      await app.workoutLog.linkSuperset(a, b);
      await app.workoutLog.tickSet(await app.workoutLog.addSet(a));
      expect(app.restTimer.remaining, isNull);
      await app.workoutLog.tickSet(await app.workoutLog.addSet(b));
      expect(app.restTimer.remaining, isNotNull);
      await app.restTimer.skip();
      await app.workoutLog.tickSet(await app.workoutLog.addSet(c));
      expect(app.restTimer.remaining, isNotNull);
    });

    test('a removed Exercise leaves the Superset; one Exercise alone is not a Superset', () async {
      await app.workoutLog.linkSuperset(a, b);
      await app.workoutLog.linkSuperset(a, c);
      await app.workoutLog.unlinkSuperset(b);
      expect(await groups(), [(a, 1), (c, 1), (b, null)]);
      await app.workoutLog.unlinkSuperset(a);
      expect(await groups(), [(a, null), (c, null), (b, null)]);

      await app.workoutLog.linkSuperset(a, c);
      await app.workoutLog.removeExercise(c);
      expect(await groups(), [(a, null), (b, null)]);
    });

    test('a move never splits a Superset', () async {
      final d = await app.workoutLog.addExercise(w, bench);
      await app.workoutLog.linkSuperset(b, c); // a [b c] d
      Future<List<int>> after(int id, int index) async {
        await app.workoutLog.moveExercise(id, index);
        return [for (final e in await logged(w)) e.id];
      }

      expect(await after(a, 1), [b, c, a, d]); // down into it: past it
      expect(await after(a, 1), [a, b, c, d]); // up into it: past it
      expect(await after(c, 1), [a, c, b, d]); // inside it: new order
      expect(await after(c, 3), [a, d, c, b]); // out of it: all of it moves
      expect(await after(b, 0), [c, b, a, d]);
    });

    test('a backup keeps the Superset', () async {
      await app.workoutLog.linkSuperset(a, b);
      final json = await app.backup.export();
      await app.workoutLog.deleteWorkout(w);
      await app.backup.import(json);
      expect(await groups(), [(a, 1), (b, 1), (c, null)]);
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

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.tap(f);
      await settle(t);
    }

    Future<void> options(WidgetTester t, String name) =>
        tap(t, find.byWidgetPredicate((w) => w is AppIconButton && w.tooltip == '$name options'));

    testWidgets('add to superset shows the label; remove from superset takes it away', (t) async {
      final handle = t.ensureSemantics();
      t.view.physicalSize = const Size(390, 1400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      late int w;
      await t.runAsync(() async {
        await setUpApp();
        w = await app.workoutLog.startWorkout();
        for (final id in [bench, press, fly]) {
          await app.workoutLog.addExercise(w, id);
        }
      });
      addTearDown(() => t.runAsync(app.close));
      await t.pumpWidget(ShadApp(theme: appTheme(), home: WorkoutScreen(app: app, workoutId: w)));
      await settle(t);
      expect(find.textContaining('Rest Timer:'), findsNWidgets(3));

      await options(t, 'Zz Bench');
      expect(find.text('Remove from superset'), findsNothing);
      await tap(t, find.text('Add to superset'));
      await tap(t, find.text('Zz Press').last);
      expect(find.text('Superset A'), findsNWidgets(2));
      // One rest time for the Superset, the one of its last Exercise.
      expect(find.textContaining('Rest Timer:'), findsNWidgets(2));
      await options(t, 'Zz Bench');
      await tap(t, find.text('Rest Timer'));
      await tap(t, find.text('2:30'));
      await tap(t, find.text('Done'));
      final saved = (await t.runAsync(() => logged(w)))!;
      expect([for (final e in saved) e.exercise.restSeconds], [null, 150, null]);
      expect(find.text('Rest Timer: 2min 30s'), findsOneWidget);

      await options(t, 'Zz Press');
      await tap(t, find.text('Remove from superset'));
      expect(find.textContaining('Superset'), findsNothing);
      handle.dispose();
    });
  });
}
