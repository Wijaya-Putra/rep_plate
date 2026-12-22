import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/eating_window/eating_window.dart';
import 'package:rep_plate/screens/custom_exercise_screen.dart';
import 'package:rep_plate/screens/copy_meal_sheet.dart';
import 'package:rep_plate/screens/eating_window_screen.dart';
import 'package:rep_plate/screens/exercises_screen.dart';
import 'package:rep_plate/screens/history_screens.dart';
import 'package:rep_plate/screens/meal_slot_sheet.dart';
import 'package:rep_plate/screens/quick_add_screen.dart';
import 'package:rep_plate/screens/routines_screen.dart';
import 'package:rep_plate/screens/settings_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/weekly_review_screen.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Every sheet that picks a value marks the current one (#131).
void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> show(WidgetTester t, Widget page) async {
    t.view.physicalSize = const Size(400, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(theme: appTheme(), home: page));
    await settle(t);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await settle(t);
  }

  /// The row of [value] is the only marked one.
  void expectMarked(Object value) {
    expect(find.byKey(ValueKey('sheet-check-$value')), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.selectedTint), findsOneWidget);
  }

  void expectNoneMarked() =>
      expect(find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.selectedTint), findsNothing);

  /// Ends the timers of a screen.
  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('the Review day sheet marks the current day', (t) async {
    await t.runAsync(() async =>
        app.weeklyReview.saveSettings((await app.weeklyReview.settings()).copyWith(reviewDay: 3)));
    await show(t, WeeklyReviewScreen(app: app));
    await tap(t, find.text('Review day'));
    expectMarked(3);
    await close(t);
  });

  group('the Set type sheet marks the current Set Type', () {
    Finder setButton() => find.bySemanticsLabel(RegExp('Change set type'));

    Future<Exercise> exercise() => app.training.createExercise(name: 'Press Test', type: ExerciseType.weightReps);

    Future<int> workout({required bool finish}) async {
      final w = await app.workoutLog.startWorkout();
      final item = await app.workoutLog.addExercise(w, (await exercise()).id);
      await app.workoutLog.addSet(item, type: SetType.dropSet, weightKg: 50, reps: 5);
      if (finish) await app.workoutLog.finishWorkout(w, tickAll: true);
      return w;
    }

    testWidgets('in the active Workout', (t) async {
      final w = (await t.runAsync(() => workout(finish: false)))!;
      await show(t, WorkoutScreen(app: app, workoutId: w));
      await tap(t, setButton());
      expectMarked(SetType.dropSet);
      await tap(t, find.text('Failure'));
      await tap(t, setButton());
      expectMarked(SetType.failure);
      await close(t);
    });

    testWidgets('in Edit workout', (t) async {
      final w = (await t.runAsync(() => workout(finish: true)))!;
      await show(t, EditWorkoutScreen(app: app, workoutId: w));
      await tap(t, setButton());
      expectMarked(SetType.dropSet);
    });

    testWidgets('in the Routine editor', (t) async {
      final r = (await t.runAsync(() async {
        final r = await app.routines.create('Push');
        await app.routines.addSet(await app.routines.addExercise(r, (await exercise()).id), type: SetType.warmUp);
        return r;
      }))!;
      await show(t, RoutineScreen(app: app, routineId: r));
      await tap(t, setButton());
      expectMarked(SetType.warmUp);
    });
  });

  testWidgets('Settings marks the current weekday; the reminder choices are actions', (t) async {
    await t.runAsync(() => app.settings.save(weekStartDay: DateTime.saturday, weightReminderDay: DateTime.friday));
    await show(t, SettingsScreen(app: app));
    await tap(t, find.text('First day of the week'));
    expectMarked(DateTime.saturday);
    await tap(t, find.text('Saturday').last);
    await tap(t, find.text('Log food'));
    expectNoneMarked();
    await tap(t, find.textContaining('First time'));
    await tap(t, find.text('Cancel'));
    await tap(t, find.text('Log weight'));
    expectNoneMarked();
    await tap(t, find.text('Day: Friday'));
    expectMarked(DateTime.friday);
  });

  testWidgets('the Eating length sheet marks the current length', (t) async {
    await t.runAsync(() => app.settings.save(eatingWindow: const EatingWindow(start: 720, length: 7 * 60)));
    await show(t, EatingWindowScreen(app: app));
    await tap(t, find.text('7 h'));
    expectMarked(7);
  });

  testWidgets('the Meal Slot sheets mark the current Meal Slot', (t) async {
    final slots = (await t.runAsync(app.foodLog.mealSlots))!;
    await show(t, QuickAddScreen(app: app, slot: slots[1].id));
    await tap(t, find.text(slots[1].name));
    expectMarked(slots[1].id);

    await close(t);
    await show(t, Builder(builder: (context) => AppButton('Open',
        onPressed: () => pickMealSlot(context, app, day: DateTime(2026, 12, 8), selected: slots[2].id))));
    await tap(t, find.text('Open'));
    expectMarked(slots[2].id);
  });

  testWidgets('Copy a meal marks the source, and the target in its sheet', (t) async {
    final day = DateTime(2026, 12, 8);
    final slots = (await t.runAsync(() async {
      final slots = await app.foodLog.mealSlots();
      final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
      await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 7, 12), slot: slots[1].id);
      return slots;
    }))!;
    await show(t, Builder(builder: (context) => AppButton('Open',
        onPressed: () => showCopyMeal(context, app, day: day, slot: slots[2].id, today: day))));
    await tap(t, find.text('Open'));
    expectMarked(slots[1].id);
    await tap(t, find.text('${slots[2].name} · today'));
    expect(find.byKey(ValueKey('sheet-check-${slots[2].id}')), findsOneWidget);
  });

  testWidgets('the equipment and muscle sheets mark the current choice', (t) async {
    await t.runAsync(app.training.muscles);
    await show(t, ExercisesScreen(app: app));
    await tap(t, find.text('All equipment'));
    expectMarked('');
    await tap(t, find.text('Barbell').last);
    await tap(t, find.text('Barbell').first);
    expectMarked('barbell');

    await close(t);
    await show(t, CustomExerciseScreen(app: app));
    await tap(t, find.bySemanticsLabel(RegExp('^Equipment: ')));
    expectMarked('');
    expect(find.text('None'), findsOneWidget);
  });
}
