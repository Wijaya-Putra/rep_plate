import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/history_screens.dart';
import 'package:rep_plate/screens/home_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime.now().subtract(const Duration(days: 2));
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Clock clock;
  late AppLayer app;
  late int bench;

  Future<void> setUpApp() async {
    clock = _Clock();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    bench = (await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps)).id;
  }

  /// Starts a Workout with Bench Sets of these weights, 5 reps each. Returns the ids.
  Future<(int, List<int>)> start(List<double> kgs, {int? routineId, SetType type = SetType.normal}) async {
    final w = await app.workoutLog.startWorkout(routineId: routineId);
    final e = await app.workoutLog.addExercise(w, bench);
    return (w, [for (final kg in kgs) await app.workoutLog.addSet(e, weightKg: kg, reps: 5, type: type)]);
  }

  Future<void> past(double kg) async {
    final (w, _) = await start([kg]);
    await app.workoutLog.finishWorkout(w, tickAll: true);
    clock.time = clock.time.add(const Duration(days: 1));
  }

  group('app layer', () {
    setUp(setUpApp);
    tearDown(() => app.close());

    test("a Workout takes the Routine's name, or 'Workout', and the user can change it", () async {
      final routine = await app.routines.create('Push day');
      final (w, _) = await start([], routineId: routine);
      expect((await app.workoutLog.workout(w)).name, 'Push day');
      await app.routines.rename(routine, 'Other');
      expect((await app.workoutLog.workout(w)).name, 'Push day');
      await app.workoutLog.renameWorkout(w, 'Chest');
      expect((await app.workoutLog.workout(w)).name, 'Chest');
      final json = await app.backup.export();
      await app.workoutLog.deleteWorkout(w);
      await app.backup.import(json);
      expect((await app.workoutLog.activeWorkout())!.name, 'Chest');
      await app.workoutLog.deleteWorkout(w);
      final (empty, _) = await start([]);
      expect((await app.workoutLog.workout(empty)).name, 'Workout');
    });

    test('finishing removes unticked Sets, or ticks them all', () async {
      final (a, sets) = await start([60, 70]);
      await app.workoutLog.tickSet(sets.first);
      await app.workoutLog.finishWorkout(a);
      expect([for (final s in (await app.workoutLog.workout(a)).exercises.single.sets) s.weightKg], [60]);

      final (b, _) = await start([60, 70]);
      await app.workoutLog.finishWorkout(b, tickAll: true);
      expect([for (final s in (await app.workoutLog.workout(b)).exercises.single.sets) (s.weightKg, s.done)],
          [(60, true), (70, true)]);
      // The other Workout keeps its own Sets.
      expect((await app.workoutLog.workout(a)).exercises.single.sets, hasLength(1));
    });

    test('an Exercise without ticked Sets leaves the previous result and the records alone', () async {
      await past(80);
      final (w, _) = await start([100]);
      await app.workoutLog.finishWorkout(w);
      clock.time = clock.time.add(const Duration(hours: 1));
      expect([for (final s in await app.workoutLog.previousSets(bench)) s.weightKg], [80]);
      expect(await app.trainingStats.history(bench), hasLength(1));

      final row = (await app.training.createExercise(name: 'Row', type: ExerciseType.weightReps)).id;
      final skipped = await app.workoutLog.startWorkout();
      await app.workoutLog.addExercise(skipped, row);
      await app.workoutLog.finishWorkout(skipped);
      clock.time = clock.time.add(const Duration(hours: 1));
      final first = await app.workoutLog.startWorkout();
      await app.workoutLog.addSet(await app.workoutLog.addExercise(first, row), weightKg: 50, reps: 5);
      await app.workoutLog.finishWorkout(first, tickAll: true);
      // The first result of an Exercise beats nothing.
      expect((await app.trainingStats.recent()).first.personalRecords, 0);
    });

    test('a ticked Set is a new Personal Record only when it beats every earlier weight', () async {
      Future<(double, double)?> tick(int w, int set) async {
        await app.workoutLog.tickSet(set);
        final r = await app.trainingStats.newRecord(w, set);
        return r == null ? null : (r.set.weightKg!, r.beatKg);
      }

      final (first, firstSets) = await start([77.5]);
      expect(await tick(first, firstSets.single), isNull); // nothing to beat
      await app.workoutLog.finishWorkout(first);
      clock.time = clock.time.add(const Duration(days: 1));

      final (w, sets) = await start([77.5, 80, 80, 82.5, 90]);
      expect(await tick(w, sets[0]), isNull);
      expect(await tick(w, sets[1]), (80, 77.5));
      expect(await tick(w, sets[2]), isNull); // the same weight again
      expect(await tick(w, sets[3]), (82.5, 80));
      expect(await app.trainingStats.newRecord(w, sets[4]), isNull); // not ticked
      await app.workoutLog.deleteWorkout(w);

      final (warm, warmSets) = await start([200], type: SetType.warmUp);
      expect(await tick(warm, warmSets.single), isNull);
    });

    test('setDuration replaces the saved duration', () async {
      final (w, _) = await start([60]);
      await app.workoutLog.finishWorkout(w, tickAll: true);
      await app.workoutLog.setDuration(w, const Duration(minutes: 45, seconds: 30));
      expect((await app.workoutLog.workout(w)).duration, const Duration(minutes: 45, seconds: 30));
    });

    test('discarding the Workout in progress stops its rest timer', () async {
      final (w, sets) = await start([60]);
      await app.workoutLog.tickSet(sets.single);
      expect(app.restTimer.remaining, isNotNull);
      await app.workoutLog.deleteWorkout(w);
      expect(app.restTimer.remaining, isNull);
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

    /// Opens a running Workout with a ticked 60 kg Set and unticked 80 and 85 kg Sets, after a 77.5 kg record.
    Future<int> open(WidgetTester t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      late int w;
      await t.runAsync(() async {
        await setUpApp();
        await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
            activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
        await past(77.5);
        clock.time = DateTime.now().subtract(const Duration(minutes: 12, seconds: 20));
        final routine = await app.routines.create('Push day');
        final (id, sets) = await start([60, 80, 85], routineId: routine);
        w = id;
        clock.time = DateTime.now();
        await app.workoutLog.tickSet(sets.first);
      });
      addTearDown(() => t.runAsync(app.close));
      await t.pumpWidget(ShadApp(
          theme: appTheme(),
          home: Builder(
              builder: (c) => Center(
                  child: ShadButton(
                      onPressed: () => pushScreen<void>(c, WorkoutScreen(app: app, workoutId: w)),
                      child: const Text('Open'))))));
      await t.tap(find.text('Open'));
      await settle(t);
      return w;
    }

    Future<List<double?>> saved(WidgetTester t, int w) async => [
          for (final s in (await t.runAsync(() => app.workoutLog.workout(w)))!.exercises.single.sets) s.weightKg
        ];

    testWidgets('finish with unticked Sets: keep going, then finish without them', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      expect(find.text("2 sets aren't ticked"), findsOneWidget);
      await t.tap(find.text('Keep going'));
      await settle(t);
      expect((await t.runAsync(app.workoutLog.activeWorkout))?.id, w);

      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Finish without them'));
      await settle(t);
      expect(await saved(t, w), [60]);
      expect(find.text('Workout complete'), findsOneWidget);
      expect(find.text('Push day'), findsOneWidget);
      expect(t.widget<ShadInput>(find.byType(ShadInput).first).controller!.text, matches(r'^12:2\d$'));
      expect(find.text('300 kg'), findsWidgets);
      expect(find.textContaining('Estimate from the MET'), findsOneWidget);
      await t.tap(find.text('Save workout'));
      await settle(t);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('a finished Workout behind the sheet does not show its own Sets as the previous ones', (t) async {
      await open(t);
      expect(find.text('77.5 kg × 5'), findsOneWidget);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      expect(find.text('Workout complete'), findsOneWidget);
      expect(find.text('60 kg × 5'), findsNothing);
      expect(find.text('77.5 kg × 5'), findsOneWidget);
    });

    testWidgets('the live Volume leaves out warm-up Sets and assistance, as the saved Volume does', (t) async {
      final w = await open(t); // 60 kg × 5 is ticked
      await t.runAsync(() async {
        final dip = await app.training.createExercise(name: 'Dip', type: ExerciseType.assistedBodyweight);
        for (final (id, type, kg) in [(bench, SetType.warmUp, 40.0), (dip.id, SetType.normal, 20.0)]) {
          final item = await app.workoutLog.addExercise(w, id);
          await app.workoutLog.tickSet(await app.workoutLog.addSet(item, type: type, weightKg: kg, reps: 10));
        }
      });
      await settle(t);
      expect(find.text('300 kg'), findsOneWidget);
      expect((await t.runAsync(() => app.trainingStats.summary(w)))!.volumeKg, 1125, reason: '300 + the unticked 825');
    });

    testWidgets('bad Calories Burnt text shows an error under the field, which goes when the text changes', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      await t.enterText(find.byType(ShadInput).at(1), '1.2.3');
      await t.ensureVisible(find.text('Save workout'));
      await t.tap(find.text('Save workout'));
      await settle(t);
      final error = find.text('Type the calories in kcal');
      expect(error, findsOneWidget);
      expect(t.getRect(error).top, greaterThanOrEqualTo(t.getRect(find.byType(ShadInput).at(1)).bottom));
      expect(find.text('Workout complete'), findsOneWidget);
      await t.enterText(find.byType(ShadInput).at(1), '123');
      await t.pump();
      expect(error, findsNothing);
      await t.ensureVisible(find.text('Save workout'));
      await t.tap(find.text('Save workout'));
      await settle(t);
      expect((await t.runAsync(() => app.workoutLog.workout(w)))!.caloriesBurntOverride, 123);
    });

    testWidgets('with the keyboard open the rest bar sits on it and the Sets end at the bar', (t) async {
      await open(t); // a rest runs
      final height = t.view.physicalSize.height;
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pump();
      expect(t.getRect(find.byType(ListView)).bottom, t.getRect(find.text('Skip')).center.dy - 34 - 4);
      expect(t.getRect(find.text('Skip')).center.dy, height - 300 - 34);
    });

    testWidgets('the summary stays at the top while the Workout scrolls', (t) async {
      await open(t);
      final before = t.getTopLeft(find.text('Volume')).dy;
      await t.drag(find.byType(ListView), const Offset(0, -300));
      await t.pump();
      expect(t.getTopLeft(find.text('Volume')).dy, before);
    });

    testWidgets('the edited duration in the finish sheet is the saved duration', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      await t.enterText(find.byType(ShadInput).first, '45:30');
      await t.tap(find.text('Save workout'));
      await settle(t);
      expect((await t.runAsync(() => app.workoutLog.workout(w)))!.duration, const Duration(minutes: 45, seconds: 30));
    });

    for (final button in ['Save workout', 'Skip calories']) {
      testWidgets('$button with a bad duration shows a message, stays open and saves nothing', (t) async {
        final w = await open(t);
        await t.tap(find.text('Finish'));
        await settle(t);
        await t.tap(find.text('Tick all and finish'));
        await settle(t);
        await t.enterText(find.byType(ShadInput).first, '45');
        await t.ensureVisible(find.text(button));
        await t.tap(find.text(button));
        await settle(t);
        expect(find.text('Enter the duration as m:ss, such as 52:30'), findsOneWidget);
        expect(find.text('Workout complete'), findsOneWidget);
        expect((await t.runAsync(() => app.workoutLog.workout(w)))!.duration!.inMinutes, 12);
        await t.enterText(find.byType(ShadInput).first, '45:00');
        await t.pump(const Duration(seconds: 6));
        await t.pump(const Duration(seconds: 1)); // the message has gone
        await t.tap(find.text(button));
        await settle(t);
        expect((await t.runAsync(() => app.workoutLog.workout(w)))!.duration, const Duration(minutes: 45));
      });
    }

    testWidgets('a Workout of less than a second can be saved with its own duration', (t) async {
      final w = await open(t);
      await t.runAsync(() => app.workoutLog.setDuration(w, Duration.zero));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(ShadApp(
          theme: appTheme(),
          home: Builder(
              builder: (c) => AppButton('Sheet',
                  onPressed: () => showAppSheet<void>(c, (_) => WorkoutCompleteSheet(app: app, workoutId: w))))));
      await t.tap(find.text('Sheet'));
      await settle(t);
      await t.tap(find.text('Save workout'));
      await settle(t);
      expect(find.text('Workout complete'), findsNothing);
    });

    testWidgets('Calories Burnt has a decimal keyboard, here and in Edit workout', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      const decimal = TextInputType.numberWithOptions(decimal: true);
      expect(t.widget<ShadInput>(find.byType(ShadInput).at(1)).keyboardType, decimal);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(ShadApp(theme: appTheme(), home: EditWorkoutScreen(app: app, workoutId: w)));
      await settle(t);
      expect(t.widget<ShadInput>(find.byType(ShadInput).last).keyboardType, decimal);
    });

    testWidgets('a bad duration is not saved', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      await t.enterText(find.byType(ShadInput).first, 'abc');
      await t.tap(find.text('Save workout'));
      await settle(t);
      expect(find.text('Workout complete'), findsOneWidget);
      expect((await t.runAsync(() => app.workoutLog.workout(w)))!.duration!.inMinutes, 12);
    });

    testWidgets('typing a duration moves the estimate, and Skip calories keeps the duration', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      final kcal = t.widget<ShadInput>(find.byType(ShadInput).at(1)).controller!;
      final before = kcal.text;
      await t.enterText(find.byType(ShadInput).first, '120:00');
      await settle(t);
      expect(kcal.text, isNot(before));
      expect(find.textContaining('~${kcal.text} kcal'), findsOneWidget);
      await t.ensureVisible(find.text('Skip calories'));
      await t.tap(find.text('Skip calories'));
      await settle(t);
      final saved = (await t.runAsync(() => app.workoutLog.workout(w)))!;
      expect(saved.duration, const Duration(hours: 2));
      expect(saved.caloriesBurntOverride, isNull);
    });

    testWidgets('tick all and finish saves every Set and counts the record', (t) async {
      final w = await open(t);
      await t.tap(find.text('Finish'));
      await settle(t);
      await t.tap(find.text('Tick all and finish'));
      await settle(t);
      expect(await saved(t, w), [60, 80, 85]);
      expect(find.descendant(of: find.byType(WorkoutCompleteSheet), matching: find.text('1,125 kg')), findsOneWidget);
      final records = find.ancestor(of: find.text('Personal Records'), matching: find.byType(Column)).first;
      expect(find.descendant(of: records, matching: find.text('1')), findsOneWidget);
    });

    testWidgets('a new Personal Record shows a message when the Set is ticked', (t) async {
      final handle = t.ensureSemantics();
      await open(t);
      await t.tap(find.bySemanticsLabel('Mark set 2 done'));
      await settle(t);
      expect(find.text('New PR!'), findsOneWidget);
      expect(find.text('Bench · 80 kg × 5 · beat 77.5 kg'), findsOneWidget);
      await t.pump(const Duration(seconds: 6));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('New PR!'), findsNothing);
      handle.dispose();
    });

    testWidgets('options rename the Workout, and discard it after a confirmation', (t) async {
      final handle = t.ensureSemantics();
      final w = await open(t);
      Future<void> option(String label) async {
        await t.tap(find.bySemanticsLabel('Workout options'));
        await settle(t);
        await t.tap(find.text(label));
        await settle(t);
      }

      await option('Rename workout');
      await t.enterText(find.byType(EditableText).last, 'Chest');
      await t.tap(find.text('Save'));
      await settle(t);
      expect((await t.runAsync(() => app.workoutLog.workout(w)))!.name, 'Chest');

      await option('Discard workout');
      expect(find.text('Discard this workout?'), findsOneWidget);
      expect(find.text("12 minutes and 1 ticked set will be lost. This can't be undone."), findsOneWidget);
      await t.tap(find.text('Keep going'));
      await settle(t);
      expect(await t.runAsync(app.workoutLog.activeWorkout), isNotNull);

      await option('Discard workout');
      await t.tap(find.text('Discard workout'));
      await settle(t);
      expect(await t.runAsync(app.workoutLog.activeWorkout), isNull);
      expect(find.text('Open'), findsOneWidget);
      handle.dispose();
    });

    testWidgets("Home offers 'Resume workout' and the bar shows the Workout", (t) async {
      await open(t);
      t.view.reset(); // the test font is too wide for Home on a phone
      await t.pumpWidget(ShadApp(
          key: UniqueKey(),
          theme: appTheme(),
          home: Column(children: [Expanded(child: HomeBody(app: app)), ActiveWorkoutBar(app: app)])));
      await settle(t);
      expect(find.text('Start workout'), findsNothing);
      expect(find.textContaining('Push day · 12:'), findsOneWidget);
      expect(find.textContaining('Bench · Set 2 of 3 · rest 1:'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      await t.tap(find.text('Resume workout'));
      await settle(t);
      expect(find.byType(WorkoutScreen), findsOneWidget);
    });
  });
}
