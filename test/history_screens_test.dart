import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/history_screens.dart';
import 'package:rep_plate/screens/profile_shortcuts.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/weight_screen.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 2, 18);
  @override
  DateTime now() => time;
}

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

  Future<void> show(WidgetTester t, Widget page) async {
    t.view.physicalSize = const Size(800, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: page, builder: appBuilder));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await settle(t);
  }

  /// A finished one-hour Workout on [day] with one Bench Set of [kg] × 5.
  Future<int> workout(WidgetTester t, String name, DateTime day, double kg) async {
    late int w;
    await t.runAsync(() async {
      final all = await app.training.exercises(query: 'Bench Test');
      final bench = all.firstOrNull ?? await app.training.createExercise(name: 'Bench Test', type: ExerciseType.weightReps);
      clock.time = day;
      w = await app.workoutLog.startWorkout();
      await app.workoutLog.renameWorkout(w, name);
      final e = await app.workoutLog.addExercise(w, bench.id);
      await app.workoutLog.addSet(e, weightKg: kg, reps: 5);
      clock.time = day.add(const Duration(hours: 1));
      await app.workoutLog.finishWorkout(w, tickAll: true);
    });
    return w;
  }

  /// The color that a button gives its label.
  Color? labelColor(WidgetTester t, String label) => DefaultTextStyle.of(t.element(find.text(label))).style.color;

  testWidgets('History groups Workouts by month with the totals of this month', (t) async {
    await workout(t, 'Legs', DateTime(2026, 11, 30, 18), 70);
    await workout(t, 'Push day', DateTime(2026, 12, 2, 18), 80);
    await workout(t, 'Pull day', DateTime(2026, 12, 4, 18), 60);
    await show(t, WorkoutHistoryScreen(app: app, now: DateTime(2026, 12, 9)));
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('2h 0m'), findsOneWidget);
    expect(find.text('700'), findsOneWidget); // 400 + 300 kg of December
    expect(find.text('Wed 2 Dec · 60 min · 400 kg · 1 PR'), findsOneWidget);

    await tap(t, find.text('Push day'));
    expect(find.byType(WorkoutDetailScreen), findsOneWidget);
  });

  testWidgets('a past Workout marks its record and repeats', (t) async {
    await workout(t, 'Legs', DateTime(2026, 11, 30, 18), 70);
    final w = await workout(t, 'Push day', DateTime(2026, 12, 2, 18, 5), 80);
    await show(t, WorkoutDetailScreen(app: app, workoutId: w));
    expect(find.text('Wed 2 Dec · 18:05 – 19:05'), findsOneWidget);
    expect(find.text('PR 80×5'), findsOneWidget);
    expect(find.text('80×5'), findsOneWidget);

    await tap(t, find.text('Repeat this workout'));
    expect(find.byType(WorkoutScreen), findsOneWidget);
    final active = await t.runAsync(app.workoutLog.activeWorkout);
    expect(active!.name, 'Push day');
    expect(active.exercises.single.sets.single.weightKg, 80);
  });

  testWidgets('Repeat while a Workout runs opens the running one and says why', (t) async {
    final w = await workout(t, 'Push day', DateTime(2026, 12, 2, 18), 80);
    final running = await t.runAsync(app.workoutLog.startWorkout);
    await show(t, WorkoutDetailScreen(app: app, workoutId: w));
    await tap(t, find.text('Repeat this workout'));
    expect(find.text('Finish or discard the running workout to repeat this one.'), findsOneWidget);
    expect((await t.runAsync(app.workoutLog.activeWorkout))!.id, running);
    await t.pump(const Duration(seconds: 6)); // the toast
  });

  testWidgets('Edit changes name, duration and Sets on Save; Close keeps the old values', (t) async {
    final w = await workout(t, 'Push day', DateTime(2026, 12, 2, 18), 80);
    await show(t, WorkoutDetailScreen(app: app, workoutId: w));
    await tap(t, find.bySemanticsLabel('Edit workout'));
    await t.enterText(find.byType(EditableText).first, 'Nope');
    await tap(t, find.bySemanticsLabel('Close'));
    expect(find.text('Push day'), findsOneWidget);

    await tap(t, find.bySemanticsLabel('Edit workout'));
    // Name, Date, Duration, weight, reps, Calories Burnt.
    await t.enterText(find.byType(EditableText).at(0), 'Chest');
    await t.enterText(find.byType(EditableText).at(2), '45:00');
    await t.enterText(find.byType(EditableText).at(3), '85');
    await tap(t, find.text('+ Add Set'));
    await tap(t, find.text('Save'));
    expect(find.byType(EditWorkoutScreen), findsNothing);
    final saved = (await t.runAsync(() => app.workoutLog.workout(w)))!;
    expect((saved.name, saved.duration), ('Chest', const Duration(minutes: 45)));
    expect([for (final s in saved.exercises.single.sets) (s.weightKg, s.reps)], [(85, 5), (85, 5)]);
    expect(find.text('85×5'), findsNWidgets(2));
  });

  testWidgets('Delete workout in Edit goes back past the deleted Workout', (t) async {
    await workout(t, 'Push day', DateTime(2026, 12, 2, 18), 80);
    await show(t, WorkoutHistoryScreen(app: app, now: DateTime(2026, 12, 9)));
    await tap(t, find.text('Push day'));
    await tap(t, find.bySemanticsLabel('Edit workout'));
    await tap(t, find.text('Delete workout'));
    await tap(t, find.text('Delete'));
    expect(find.byType(WorkoutDetailScreen), findsNothing);
    expect(find.text('No finished workouts yet'), findsOneWidget);
  });

  testWidgets('a rest day offers See food and Log a workout', (t) async {
    await show(t, CalendarPage(app: app, initialMonth: DateTime(2026, 12), now: DateTime(2026, 12, 12)));
    await tap(t, find.byKey(const ValueKey('day-2026-12-10')));
    expect(find.text('Rest day. No food logged, no workout.'), findsOneWidget);
    expect(find.text('See food'), findsOneWidget);

    await tap(t, find.text('Log a workout'));
    await tap(t, find.bySemanticsLabel('Close'));
    expect(await t.runAsync(app.workoutLog.pastWorkouts), isEmpty);

    await tap(t, find.text('Log a workout'));
    await tap(t, find.text('Save'));
    final logged = (await t.runAsync(app.workoutLog.pastWorkouts))!.single;
    expect(logged.startedAt, DateTime(2026, 12, 10, 12));
    expect(find.byKey(const ValueKey('mark-2026-12-10')), findsOneWidget);
  });

  testWidgets('Log weight starts at the last entry and steps by 0.1 kg; an entry can be deleted', (t) async {
    await t.runAsync(() => app.review.logWeight(78.2, date: DateTime(2026, 12, 1)));
    await show(t, WeightScreen(app: app));
    await tap(t, find.text('Log weight'));
    expect(find.textContaining('Last entry: 78.2 kg'), findsOneWidget);
    await tap(t, find.bySemanticsLabel('0.1 kg more'));
    await tap(t, find.bySemanticsLabel('0.1 kg more'));
    await tap(t, find.bySemanticsLabel('0.1 kg less'));
    await tap(t, find.text('Save'));
    var entries = (await t.runAsync(app.review.weightEntries))!;
    expect([for (final e in entries) e.kg], [78.2, 78.3]);

    await tap(t, find.byWidgetPredicate((w) => w is AppIconButton && w.tooltip == 'Options for Tue 1 Dec'));
    expect(find.text('Edit Weight Entry'), findsOneWidget);
    await tap(t, find.text('Delete entry'));
    expect(labelColor(t, 'Delete entry'), AppColors.destructive);
    expect((await t.runAsync(app.review.weightEntries))!, hasLength(2)); // it asks first
    await tap(t, find.text('Delete'));
    entries = (await t.runAsync(app.review.weightEntries))!;
    expect([for (final e in entries) e.kg], [78.3]);
  });

  testWidgets('a Set without values shows as – in the past Workout and as the previous Set', (t) async {
    late int past, running;
    await t.runAsync(() async {
      final bench = await app.training.createExercise(name: 'Bench Test', type: ExerciseType.weightReps);
      past = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(past, bench.id);
      await app.workoutLog.addSet(e, type: SetType.warmUp);
      await app.workoutLog.addSet(e);
      clock.time = clock.time.add(const Duration(hours: 1));
      await app.workoutLog.finishWorkout(past, tickAll: true);
      running = await app.workoutLog.startWorkout();
      await app.workoutLog.addSet(await app.workoutLog.addExercise(running, bench.id));
    });
    await show(t, WorkoutDetailScreen(app: app, workoutId: past));
    expect(find.text('–'), findsOneWidget);
    expect(find.text('W –'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await show(t, WorkoutScreen(app: app, workoutId: running));
    expect(find.text('–'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Edit workout has a red Delete workout, and Date is as high as Duration', (t) async {
    final w = await workout(t, 'Push day', DateTime(2026, 12, 2, 18), 80);
    await show(t, EditWorkoutScreen(app: app, workoutId: w));
    expect(labelColor(t, 'Delete workout'), AppColors.destructive);
    Finder box(String text) => find.ancestor(of: find.text(text), matching: find.byType(ShadDecorator)).first;
    expect(t.getRect(box('Wed 2 Dec')).height, t.getRect(box('60:00')).height);
    expect(t.getRect(box('Wed 2 Dec')).top, t.getRect(box('60:00')).top);
  });

  testWidgets('a message shows above the keyboard, also over a sheet, and goes down with it', (t) async {
    await t.runAsync(() => app.review.logWeight(78.2, date: DateTime(2026, 12, 1)));
    await show(t, WeightScreen(app: app));
    await tap(t, find.text('Log weight'));
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pump();
    await t.enterText(find.byType(EditableText), '900');
    await tap(t, find.text('Save'));
    expect(find.text('Type a weight from 30 to 300 kg'), findsOneWidget);
    expect(t.getRect(find.byType(ShadToast)).bottom, 1800 - 300 - 16);
    t.view.viewInsets = FakeViewPadding.zero;
    await t.pump();
    expect(t.getRect(find.byType(ShadToast)).bottom, 1800 - 16);
    await t.pump(const Duration(seconds: 6));
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('Log weight has "kg" on the line of the number', (t) async {
    await t.runAsync(() => app.review.logWeight(78.2, date: DateTime(2026, 12, 1)));
    await show(t, WeightScreen(app: app));
    await tap(t, find.text('Log weight'));
    double line(RenderBox box) =>
        box.localToGlobal(Offset(0, box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!)).dy;
    final number = t.state<EditableTextState>(find.byType(EditableText)).renderEditable;
    expect(line(t.renderObject<RenderBox>(find.text('kg'))), moreOrLessEquals(line(number), epsilon: 1));
  });
}
