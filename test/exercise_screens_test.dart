import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/custom_exercise_screen.dart';
import 'package:rep_plate/screens/exercise_detail_screen.dart';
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
    expect(find.bySemanticsLabel('Top set weight went from 77.5 kg to 80 kg over 2 sessions'), findsOneWidget);
    expect(find.text('Wed 9 Dec · Upper body'), findsOneWidget);
    expect(find.text('60×8 · 80×5'), findsOneWidget);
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
    expect(find.text('No sessions yet'), findsOneWidget);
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
}
