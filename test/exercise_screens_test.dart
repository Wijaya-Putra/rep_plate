import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/custom_exercise_screen.dart';
import 'package:rep_plate/screens/exercise_detail_screen.dart';
import 'package:rep_plate/screens/exercises_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 12, 2, 18);
  @override
  DateTime now() => time;
}

void main() {
  late AppLayer app;
  late _Clock clock;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock = _Clock()));
  tearDown(() => app.close());

  /// Alternates real time and frames, so that database work of the screen ends.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
  }

  Future<void> show(WidgetTester t, Widget page) async {
    t.view.physicalSize = const Size(800, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(home: page));
    await settle(t);
  }

  Future<void> workout(Exercise e, String name, List<(SetType, double?, int)> sets) async {
    final w = await app.workoutLog.startWorkout();
    await app.workoutLog.renameWorkout(w, name);
    final logged = await app.workoutLog.addExercise(w, e.id);
    for (final (type, kg, reps) in sets) {
      await app.workoutLog.addSet(logged, type: type, weightKg: kg, reps: reps);
    }
    await app.workoutLog.finishWorkout(w, tickAll: true);
  }

  testWidgets('Exercise screen shows History, Records and How to', (t) async {
    late Exercise bench;
    await t.runAsync(() async {
      bench = (await app.training.exercises(query: 'Barbell Bench Press - Medium Grip')).single;
      await workout(bench, 'Push day', [(SetType.warmUp, 100, 1), (SetType.normal, 77.5, 5)]);
      clock.time = DateTime(2026, 12, 9, 18);
      await workout(bench, 'Upper body', [(SetType.normal, 60, 8), (SetType.normal, 80, 5)]);
    });
    await show(t, ExerciseDetailScreen(app: app, exercise: bench));
    expect(find.text('Chest · Barbell · also works shoulders, triceps'), findsOneWidget);
    expect(find.text('80×5'), findsOneWidget);
    expect(find.text('93 kg'), findsOneWidget); // 80 x (1 + 5 / 30)
    expect(find.text('2'), findsOneWidget);
    expect(find.text('kg · last 2'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Recent workouts'), findsOneWidget);
    expect(find.textContaining(RegExp('sessions', caseSensitive: false)), findsNothing);
    expect(find.bySemanticsLabel('Top set weight went from 77.5 kg to 80 kg over 2 workouts'), findsOneWidget);
    expect(find.text('Wed 9 Dec · Upper body'), findsOneWidget);
    expect(find.text('60×8 · 80×5'), findsOneWidget);
    expect(find.text('W 100×1 · 77.5×5'), findsOneWidget); // as in the past Workout
    expect(find.text('Wed 2 Dec · Push day'), findsOneWidget);

    await t.tap(find.text('Records'));
    await t.pump();
    expect(find.text('Heaviest weight'), findsOneWidget);
    expect(find.text('480 kg'), findsOneWidget); // Volume of 60 x 8
    expect(find.text('77.5 kg'), findsOneWidget);
    expect(find.text('100 kg'), findsNothing); // warm-up

    await t.tap(find.text('How to'));
    await t.pump();
    expect(find.text('Weight & Reps'), findsOneWidget);
    expect(find.textContaining('1. Lie back on a flat bench'), findsOneWidget);
  });

  testWidgets('Exercise screen without Workouts says so', (t) async {
    final plank = (await t.runAsync(() => app.training.createExercise(name: 'My plank', type: ExerciseType.duration)))!;
    await show(t, ExerciseDetailScreen(app: app, exercise: plank));
    expect(find.text('No workouts yet'), findsOneWidget);
    await t.tap(find.text('Records'));
    await t.pump();
    expect(find.text('No records yet'), findsOneWidget);
    await t.tap(find.text('How to'));
    await t.pump();
    expect(find.text('No instructions for this exercise.'), findsOneWidget);
  });

  testWidgets('New exercise asks for a name, then saves equipment, muscles and any Exercise Type', (t) async {
    await t.runAsync(app.training.muscles);
    await show(t, CustomExerciseScreen(app: app));
    Future<void> pick(String box, String value) async {
      await t.tap(find.bySemanticsLabel(RegExp('^$box: ')));
      await t.pumpAndSettle();
      await t.tap(find.text(value).last);
      await t.pumpAndSettle();
    }

    await t.tap(find.text('Save exercise'));
    await t.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    await t.pump(const Duration(seconds: 6)); // the message leaves the Save button free
    await t.pumpAndSettle();

    await t.enterText(find.byType(EditableText), 'Sled march');
    await pick('Equipment', 'Machine');
    await t.tap(find.text('Glutes'));
    await t.tap(find.text('Hamstrings'));
    await t.pump();
    await pick('Main muscle', 'Glutes'); // leaves the other muscles
    for (final type in ExerciseType.values) {
      expect(find.text(type.label), findsOneWidget);
    }
    await t.tap(find.text('Weight & Distance'));
    await t.pump();
    await t.tap(find.text('Save exercise'));
    await settle(t);

    final e = (await t.runAsync(() => app.training.exercises(query: 'sled march')))!.single;
    expect((e.equipment, e.type), ('machine', ExerciseType.weightDistance));
    expect(e.primaryMuscles, ['glutes']);
    expect(e.secondaryMuscles, ['hamstrings']);
  });

  testWidgets('New timed exercise asks for Effort, Moderate by default; Edit shows it and can change it; rep-only types hide it', (t) async {
    await t.runAsync(app.training.muscles);
    Future<void> tap(String text) async {
      await t.ensureVisible(find.text(text));
      await t.pump();
      await t.tap(find.text(text));
      await t.pump();
    }

    Future<Exercise> saved() async => (await t.runAsync(() => app.training.exercises(query: 'Battle ropes')))!.single;

    await show(t, CustomExerciseScreen(app: app));
    expect(find.text('Effort (sets the MET)'), findsNothing, reason: 'Weight & Reps uses the strength MET');
    await tap('Duration');
    expect(find.textContaining('MET 5.0.'), findsOneWidget);
    await t.enterText(find.byType(EditableText), 'Battle ropes');
    await tap('Vigorous');
    expect(find.textContaining('MET 8.0.'), findsOneWidget);
    await t.tap(find.text('Save exercise'));
    await settle(t);
    expect((await saved()).met, 8.0);

    await t.pumpWidget(const SizedBox()); // Save closed the only page
    await show(t, CustomExerciseScreen(app: app, exercise: await saved()));
    expect(find.textContaining('MET 8.0.'), findsOneWidget);
    await tap('Light');
    expect(find.textContaining('MET 3.5.'), findsOneWidget);
    await t.tap(find.text('Save exercise'));
    await settle(t);
    expect((await saved()).met, 3.5);
  });

  testWidgets('Only a custom Exercise has Edit and Delete', (t) async {
    final bench = (await t.runAsync(() => app.training.exercises(query: 'Barbell Bench Press - Medium Grip')))!.single;
    await show(t, ExerciseDetailScreen(app: app, exercise: bench));
    expect(find.bySemanticsLabel('Edit exercise'), findsNothing);
    expect(find.bySemanticsLabel('Delete exercise'), findsNothing);

    final mine = (await t.runAsync(() => app.training.createExercise(name: 'Mine', type: ExerciseType.duration)))!;
    await show(t, ExerciseDetailScreen(key: UniqueKey(), app: app, exercise: mine));
    expect(find.bySemanticsLabel('Edit exercise'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete exercise'), findsOneWidget);
  });

  test('A custom Exercise can change and go; a used one keeps its type and stays', () async {
    final mine = await app.training.createExercise(name: 'Mine', type: ExerciseType.duration, muscle: 'chest');
    var e = await app.training.updateExercise(mine.id, name: ' New name ', type: ExerciseType.weightReps);
    expect((e.name, e.type), ('New name', ExerciseType.weightReps));
    expect(e.primaryMuscles, isEmpty);

    await workout(e, 'Push', [(SetType.normal, 10, 5)]);
    e = await app.training.updateExercise(mine.id, name: 'Again', type: ExerciseType.duration);
    expect((e.name, e.type), ('Again', ExerciseType.weightReps));
    expect(await app.training.deleteExercise(mine.id), isFalse);

    final unused = await app.training.createExercise(name: 'Unused', type: ExerciseType.duration);
    expect(await app.training.deleteExercise(unused.id), isTrue);
    expect(await app.training.exercises(query: 'Unused'), isEmpty);

    final builtIn = (await app.training.exercises(query: 'Barbell Bench Press - Medium Grip')).single;
    expect(await app.training.deleteExercise(builtIn.id), isFalse);
    final after = await app.training.updateExercise(builtIn.id, name: 'Changed', type: ExerciseType.duration);
    expect(after.name, builtIn.name);
  });

  testWidgets('Picker info button shows the details and does not pick', (t) async {
    await t.runAsync(() => app.training.createExercise(name: '0 mine', type: ExerciseType.duration));
    await show(t, ExercisePicker(app: app));
    await t.tap(find.bySemanticsLabel('Details of 0 mine'));
    await settle(t);
    await t.pumpAndSettle();
    expect(find.byType(ExerciseDetailScreen), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Back'));
    await t.pumpAndSettle();
    await settle(t);
    expect(find.text('Add exercises'), findsOneWidget);
  });

  /// A phone with a status bar, and a keyboard of 300 when [keyboard].
  void phone(WidgetTester t, {bool keyboard = false}) {
    t.view.physicalSize = const Size(600, 914);
    t.view.devicePixelRatio = 1;
    t.view.viewPadding = const FakeViewPadding(top: 48, bottom: 24);
    // Android takes the gesture bar out of the padding while the keyboard covers it.
    t.view.padding = FakeViewPadding(top: 48, bottom: keyboard ? 0 : 24);
    t.view.viewInsets = FakeViewPadding(bottom: keyboard ? 300 : 0);
    addTearDown(t.view.reset);
  }

  Future<void> picker(WidgetTester t, {bool keyboard = false}) async {
    await t.runAsync(() async {
      for (final n in ['one', 'two', 'three']) {
        await app.training.createExercise(name: 'Qqq $n', type: ExerciseType.weightReps);
      }
    });
    phone(t, keyboard: keyboard);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: ExercisePicker(app: app), builder: appBuilder));
    await settle(t);
    await t.enterText(find.byType(EditableText), 'qqq');
    await settle(t);
  }

  for (final (place, i) in [('first', 0), ('middle', 1), ('last', 2)]) {
    testWidgets('a picked row that is $place in the list still paints', (t) async {
      await picker(t);
      final row = find.textContaining('Qqq ').at(i);
      final name = t.widget<Text>(row).data!;
      await t.tap(row);
      await settle(t);
      expect(t.takeException(), isNull);
      expect(find.text('Add 1 exercise'), findsOneWidget);
      expect(find.text(name), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
    });
  }

  testWidgets('Add Exercise keeps its button above the keyboard, right below the list', (t) async {
    await picker(t, keyboard: true);
    final bar = t.getRect(find.byType(AppBottomBar));
    expect(bar.bottom, 914 - 300);
    expect(t.getRect(find.byType(ListView)).bottom, bar.top);
  });

  testWidgets('the filter pills start at the left', (t) async {
    await picker(t);
    expect(t.getRect(find.text('All equipment')).left, 16 + 14 + 1);
  });

  testWidgets('a Set without values shows as – in the history of its Exercise', (t) async {
    late Exercise bench;
    await t.runAsync(() async {
      bench = await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps);
      final w = await app.workoutLog.startWorkout();
      final e = await app.workoutLog.addExercise(w, bench.id);
      await app.workoutLog.addSet(e, weightKg: 80, reps: 5);
      await app.workoutLog.addSet(e);
      await app.workoutLog.finishWorkout(w, tickAll: true);
    });
    await show(t, ExerciseDetailScreen(app: app, exercise: bench));
    expect(find.text('80×5 · –'), findsOneWidget);
  });
}
