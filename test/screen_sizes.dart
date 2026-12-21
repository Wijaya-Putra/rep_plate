import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/about_screen.dart';
import 'package:rep_plate/screens/alert_popup.dart';
import 'package:rep_plate/screens/backup_screen.dart';
import 'package:rep_plate/screens/copy_meal_sheet.dart';
import 'package:rep_plate/screens/custom_exercise_screen.dart';
import 'package:rep_plate/screens/day_picker_sheet.dart';
import 'package:rep_plate/screens/delete_data_screen.dart';
import 'package:rep_plate/screens/exercise_options.dart';
import 'package:rep_plate/screens/exercise_detail_screen.dart';
import 'package:rep_plate/screens/exercises_screen.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:rep_plate/screens/history_screens.dart';
import 'package:rep_plate/screens/home_screen.dart';
import 'package:rep_plate/screens/label_prompt_screen.dart';
import 'package:rep_plate/screens/meal_prompt_screen.dart';
import 'package:rep_plate/screens/meal_review_screen.dart';
import 'package:rep_plate/screens/meal_slot_options_sheet.dart';
import 'package:rep_plate/screens/meal_slot_sheet.dart';
import 'package:rep_plate/screens/meal_slots_screen.dart';
import 'package:rep_plate/screens/sheets.dart';
import 'package:rep_plate/screens/onboarding_screen.dart';
import 'package:rep_plate/screens/profile_fields.dart';
import 'package:rep_plate/screens/profile_shortcuts.dart';
import 'package:rep_plate/screens/quick_add_screen.dart';
import 'package:rep_plate/screens/routines_screen.dart';
import 'package:rep_plate/screens/scan_label_screen.dart';
import 'package:rep_plate/screens/foods_screen.dart';
import 'package:rep_plate/screens/saved_foods_screen.dart';
import 'package:rep_plate/screens/saved_meals_screen.dart';
import 'package:rep_plate/screens/scan_review_screen.dart';
import 'package:rep_plate/screens/serving_form_screen.dart';
import 'package:rep_plate/screens/settings_screen.dart';
import 'package:rep_plate/screens/sugar_incomplete_sheet.dart';
import 'package:rep_plate/screens/targets_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:rep_plate/screens/weekly_review_screen.dart';
import 'package:rep_plate/screens/weight_screen.dart';
import 'package:rep_plate/screens/workout_popups.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:rep_plate/screens/workout_tab.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const sizes = {'small 320x568': Size(320, 568), 'normal 360x740': Size(360, 740), 'phone 411x914': Size(411, 914), 'landscape 914x411': Size(914, 411), 'tablet 800x1280': Size(800, 1280)};
const scales = [1.0, 1.3, 2.0];
const _roots = {
  'Shell/Home', 'FoodTab', 'WorkoutTab', 'ProfileTab', 'Splash', 'Welcome', 'Home first day', 'FoodTab empty',
  'WorkoutTab empty', //
};

Future<void> font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
  }
  await l.load();
}

/// The texts inside the widget that overflowed, to find it fast.
String _culprit(FlutterErrorDetails d) {
  final texts = <String>[];
  void visit(Element e) {
    final w = e.widget;
    if (w is Text && texts.length < 4) texts.add(w.data ?? w.textSpan?.toPlainText() ?? '');
    e.visitChildren(visit);
  }

  for (final node in d.informationCollector?.call() ?? const <DiagnosticsNode>[]) {
    final creator = node.value;
    if (creator is DebugCreator) visit(creator.element);
  }
  return texts.isEmpty ? '' : '"${texts.join(' | ')}"';
}

/// Draws every screen at one of [sizes] with normal and large text; fails on any overflow.
/// Each size has its own test file, so that `flutter test` runs them at the same time.
void testScreenSize(String name) {
  final size = MapEntry(name, sizes[name]!);
  testWidgets('no screen overflows at $name at any text scale', (t) async {
    await t.runAsync(() async {
      await font('Inter', ['Inter.ttf']);
      await font('Barlow Condensed', ['BarlowCondensed-SemiBold.ttf', 'BarlowCondensed-Bold.ttf']);
    });
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    final fresh = AppLayer(AppDatabase(NativeDatabase.memory())); // first day: a profile and nothing else
    late Food food;
    late Serving serving;
    late FoodLogEntry entry, quick;
    late int routine, past, active;
    late SavedMeal savedMeal;
    late Workout live;
    late Exercise benchPress;
    await t.runAsync(() async {
      await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 175, weightKg: 88.5,
          activity: ActivityLevel.veryActive, goal: Goal.lose, rateKgPerWeek: 0.5,
          name: 'Bartholomew Maximilian Wijaya-Putra'));
      await fresh.saveProfile((await app.profile())!);
      final slot = (await app.foodLog.mealSlots()).first.id;
      food = await app.nutrition.addFood('Nasi goreng spesial ayam kampung dengan telur mata sapi', FoodSource.label,
          {Nutrient.energyKcal: 1234, Nutrient.proteinG: 99, Nutrient.carbohydrateG: 250, Nutrient.fatG: 88});
      await app.foodLog.log(food, grams: 1250, at: DateTime.now(), slot: slot);
      // Yesterday, so the empty Meal Slots of today offer a copy.
      await app.foodLog.log(food, grams: 1250, at: DateTime.now().subtract(const Duration(days: 1)), slot: slot);
      await app.savedMeals.create('Sarapan standar hari latihan dengan tambahan protein', [(food.id, 1250), (food.id, 85)]);
      savedMeal = (await app.savedMeals.all()).single;
      await app.foodLog.skip(DateTime.now(), 3);
      serving = await app.nutrition.addServing(food, '1 piring besar penuh sekali', 1250, weighed: false);
      await app.foodLog.logServing(food, serving, count: 2, at: DateTime.now(), slot: slot);
      entry = (await app.foodLog.entries(DateTime.now())).last;
      await app.foodLog.quickAdd('Wedding buffet with far too many plates to name them all',
          {Nutrient.energyKcal: 99999, Nutrient.proteinG: 9999}, at: DateTime.now(), slot: slot);
      quick = (await app.foodLog.entries(DateTime.now())).firstWhere((e) => e.isQuickAdd);
      await app.review.logWeight(120.5, date: DateTime.now());
      await app.review.logWeight(121.5, date: DateTime.now().subtract(const Duration(days: 9)));
      routine = await app.routines.create('Upper body hypertrophy day with extra arm volume');
      final all = await app.training.exercises();
      final ex = all.reduce((a, b) => a.name.length > b.name.length ? a : b);
      final item = await app.routines.addExercise(routine, ex.id);
      await app.routines.addSet(item, weightKg: 222.5, reps: 100, durationSeconds: 3600, distanceKm: 42.2);
      benchPress = all.firstWhere((e) => e.name == 'Barbell Bench Press - Medium Grip');
      final bench = await app.routines.addExercise(routine, benchPress.id);
      await app.routines.addSet(bench, weightKg: 222.5, reps: 100);
      past = await app.workoutLog.startWorkout(routineId: routine);
      for (final e in (await app.workoutLog.workout(past)).exercises) {
        for (final s in e.sets) {
          await app.workoutLog.tickSet(s.id);
        }
      }
      await app.workoutLog.finishWorkout(past);
      active = await app.workoutLog.startWorkout(routineId: routine);
      live = await app.workoutLog.workout(active);
      await app.workoutLog.linkSuperset(live.exercises.first.id, live.exercises.last.id);
      await app.restTimer.skip();
      await app.workoutLog.setNote(live.exercises.first.id, 'Grip just outside the knurling, pause at the chest');
      live = await app.workoutLog.workout(active);
    });

    ProfileDraft draft() => ProfileDraft(const Profile(sex: Sex.male, ageYears: 30, heightCm: 175, weightKg: 88.5,
        activity: ActivityLevel.veryActive, goal: Goal.gain, rateKgPerWeek: 0.75));

    final screens = <String, Widget Function()>{
      'Splash': () => const SplashScreen(),
      'Welcome': () => WelcomeScreen(app: fresh),
      'SetupAbout': () => AboutYouScreen(app: fresh),
      'SetupGoal': () => GoalScreen(app: fresh, draft: draft()),
      'Home first day': () => HomeBody(app: fresh),
      'FoodTab empty': () => FoodTab(app: fresh),
      'WorkoutTab empty': () => WorkoutTab(app: fresh),
      'Popup options': () => _Open((c) => pickOne<int>(c, 'Upper body hypertrophy day with extra arm volume', [for (var i = 0; i < 8; i++) (i, 'Remove Exercise from the list $i')])),
      'Popup confirm': () => _Open((c) => confirmDialog(c, title: 'Delete Upper body hypertrophy day?', body: 'The Routine and its target Sets are deleted.', confirm: 'Delete', destructive: true)),
      'Popup name': () => _Open((c) => askRoutineName(c, 'Rename Routine', 'Push day')),
      'Popup Routine options': () => _Open((c) async => showRoutineOptions(c, app, await app.routines.routine(routine))),
      'Popup delete Routine': () => _Open((c) => confirmDeleteRoutine(c, 'Upper body hypertrophy day with extra arms')),
      'Popup date': () => _Open((c) => pickDate(c, title: 'Start date', initial: DateTime(2026, 12, 12), first: DateTime(2000), last: DateTime(2100))),
      'Popup time': () => _Open((c) => pickTime(c, DateTime(2026, 12, 12, 9, 30))),
      'Popup delete data': () => _Open((c) => showDeleteConfirm(c, title: 'Delete all data?', body: 'This removes every Food, Workout and Weight from this phone. You cannot undo it.', confirm: 'Delete everything')),
      'Popup delete selected': () => _Open((c) => showDeleteSelected(c, {DeleteCategory.foodEntries: 12345, DeleteCategory.workouts: 678, DeleteCategory.routines: 12}, (from: DateTime(2025, 11, 1), to: DateTime(2026, 11, 30)))),
      'Popup import confirm': () => _Open((c) => showAlertPopup(c, icon: popupWarning, title: 'Replace all data?', bold: 'rep_plate_backup_2026-12-01.json', body: " (saved 1 Dec 2026) will replace everything on this phone. Export a backup first if you want to keep today's data.", confirm: 'Replace with backup')),
      'Popup export done': () => _Open((c) => showExportDone(c, 'rep-plate-2026-12-11 (1).json', Uint8List(1200000), inDownloads: true)),
      'Popup remove slot': () => _Open((c) => confirmRemoveSlot(c, const MealSlot(id: 9, name: 'Afternoon snack', position: 9), 12, others: [for (var i = 0; i < 6; i++) MealSlot(id: i, name: 'Second breakfast $i', position: i)], initial: 2)),
      'Popup slot name': () => _Open((c) => showInputSheet(c, title: 'Rename Meal Slot', label: 'Name', initial: 'Afternoon snack')),
      'Popup unticked Sets': () => _Open((c) => askUnticked(c, 12)),
      'Popup discard Workout': () => _Open((c) => confirmDiscard(c, live)),
      'Popup exercise options': () => _Open((c) => showExerciseOptions(c, app, live, live.exercises.first)),
      'Popup rest time': () => _Open((c) => showRestSheet(c, app, live.exercises.first)),
      'Popup note': () => _Open((c) => editNote(c, app, live.exercises.first)),
      'ReplaceExercise': () => ReplaceExerciseScreen(app: app, logged: live.exercises.first),
      'ReorderExercises': () => ReorderExercisesScreen(app: app, workoutId: active),
      'Popup new record': () => _Open((c) async => showNewRecord(c, NewRecord(live.exercises.first.exercise, live.exercises.first.sets.first, 77.5))),
      'Popup Workout complete': () => _Open((c) => showAppSheet<void>(c, (_) => WorkoutCompleteSheet(app: app, workoutId: past))),
      'Shell/Home': () => AppShell(app: app),
      'FoodTab': () => FoodTab(app: app),
      'FoodStats': () => FoodStats(app: app),
      'FoodStats day': () => FoodStats(app: app),
      'FoodStats month': () => FoodStats(app: app),
      'Popup pick day': () => _Open((c) => showDayPicker(c, app, selected: DateTime.now(), today: DateTime.now())),
      'Popup copy meal': () => _Open((c) => showCopyMeal(c, app, day: DateTime.now(), slot: 3, today: DateTime.now())),
      'Popup Meal Slot options': () => _Open((c) => showMealSlotOptions(c, app, day: DateTime.now(), slot: const MealSlot(id: 0, name: 'Second breakfast after the morning run', position: 0), today: DateTime.now(), canCopy: true)),
      'Popup Meal Slot options empty': () => _Open((c) => showMealSlotOptions(c, fresh, day: DateTime.now(), slot: const MealSlot(id: 3, name: 'Snack', position: 3), today: DateTime.now(), canCopy: false)),
      'Popup Meal Slot options skipped': () => _Open((c) => showMealSlotOptions(c, app, day: DateTime.now(), slot: const MealSlot(id: 3, name: 'Snack', position: 3), today: DateTime.now(), canCopy: true)),
      'FoodPicker': () => FoodPickerScreen(app: app),
      'FoodPicker results': () => FoodPickerScreen(app: app),
      'FoodPicker no results': () => FoodPickerScreen(app: app),
      'Popup Meal Slot': () => _Open((c) => pickMealSlot(c, app, day: DateTime.now(), selected: 0, pickedAt: DateTime(2026, 12, 12, 12, 30))),
      'FoodForm': () => FoodFormScreen(app: app),
      'QuickAdd': () => QuickAddScreen(app: app),
      'QuickAdd edit': () => QuickAddScreen(app: app, entry: quick),
      'Entry': () => EntryScreen(app: app, foodName: food.name, food: food),
      'ServingForm': () => ServingFormScreen(app: app, food: food),
      'ServingForm edit': () => ServingFormScreen(app: app, food: food, serving: serving),
      'FoodForm edit': () => FoodFormScreen(app: app, food: food),
      'FoodForm add sugar': () => FoodFormScreen(app: app, food: food, addSugarOn: DateTime.now()),
      'Popup sugar incomplete': () => _Open((c) => showSugarIncomplete(c, app, DateTime.now())),
      'Entry edit servings': () => EntryScreen(app: app, foodName: food.name, entry: entry),
      'LabelPrompt': () => LabelPromptScreen(app: app),
      'MealPrompt': () => MealPromptScreen(app: app),
      'MealPrompt unreadable': () => MealPromptScreen(app: app),
      'MealReview': () => MealReviewScreen(app: app, items: const [
            MealItem('Nasi goreng spesial dengan telur ceplok dan ayam suwir', 1250, {Nutrient.energyKcal: 1680}),
            MealItem('Bumbu kacang', 30, {}),
          ]),
      'CameraPermission': () => ScanLabelScreen(app: app),
      'ScanReview': () => ScanReviewScreen(app: app, scan: parseLabelText('Energi total 250 kkal\nProtein 5 g')),
      'Foods': () => FoodsScreen(app: app),
      'SavedFoods': () => SavedFoodsScreen(app: app),
      'SavedMeals': () => SavedMealsScreen(app: app),
      'SavedMealForm': () => SavedMealForm(app: app, meal: savedMeal),
      'Popup SavedMealOptions': () => _Open((c) => showSavedMealOptions(c, app, savedMeal)),
      'Popup LogSavedMeal': () => _Open((c) => showLogSavedMeal(c, app, savedMeal)),
      'MealSlots': () => MealSlotsScreen(app: app),
      'WorkoutTab': () => WorkoutTab(app: app),
      'RoutineDetail': () => RoutineDetailScreen(app: app, routineId: routine),
      'RoutineEdit': () => RoutineScreen(app: app, routineId: routine),
      'WorkoutLive': () => WorkoutScreen(app: app, workoutId: active),
      'WorkoutHistory': () => WorkoutHistoryScreen(app: app),
      'WorkoutDetail': () => WorkoutDetailScreen(app: app, workoutId: past),
      'EditWorkout': () => EditWorkoutScreen(app: app, workoutId: past),
      'Exercises': () => ExercisesScreen(app: app),
      'ExerciseDetail': () => ExerciseDetailScreen(app: app, exercise: benchPress),
      'CustomExercise': () => CustomExerciseScreen(app: app),
      'ExercisePicker': () => ExercisePicker(app: app),
      'ProfileTab': () => ProfileTab(app: app),
      'ProfileForm': () => ProfileScreen(app: app),
      'Targets': () => TargetsScreen(app: app),
      'Backup': () => BackupScreen(app: app),
      'DeleteData': () => DeleteDataScreen(app: app),
      'Weight': () => WeightScreen(app: app),
      'Popup log weight': () => WeightScreen(app: app),
      'Popup edit weight': () => WeightScreen(app: app),
      'Calendar rest day': () => CalendarPage(app: app, now: DateTime(2027, 1, 31), initialMonth: DateTime(2027, 1)),
      'Measures': () => MeasuresPage(app: app),
      'Statistics': () => StatisticsPage(app: app),
      'Calendar': () => CalendarPage(app: app),
      'WeeklyReview': () => WeeklyReviewScreen(app: app),
      'Settings': () => SettingsScreen(app: app),
      'About': () => const AboutScreen(),
      'Licenses': () => const LicensesScreen(),
    };

    // Typed into the first input once the screen is open; a result is then added with one tap.
    const typed = {'MealPrompt unreadable': 'Sure! That looks like a tasty plate of sate with rice.', 'FoodPicker results': 'nasi', 'FoodPicker no results': 'ayam bakar madu pedas manis'};

    // The label scanner asks the phone for the camera permission, a photo and its text.
    void phone(String screen) {
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(const MethodChannel('rep_plate/screen'), (_) async => screen != 'CameraPermission');
      messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/image_picker'),
          (c) async => c.method == 'pickImage' ? 'label.jpg' : null);
      messenger.setMockMethodCallHandler(const MethodChannel('google_mlkit_text_recognizer'),
          (c) async => c.method == 'vision#startTextRecognizer' ? {'text': '', 'blocks': []} : null);
    }

    final found = <String, Set<String>>{};
    var where = '';
    final old = FlutterError.onError;
    FlutterError.onError = (d) {
      final text = d.exceptionAsString().split('\n').first;
      final src = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(d.toString().replaceAll('\\', '/'))?.group(0) ?? '';
      found.putIfAbsent('$text  @$src  ${_culprit(d)}', () => {}).add(where);
    };
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    for (final s in screens.entries) {
      for (final scale in scales) {
        where = '${s.key} | ${size.key} x$scale';
        t.view.physicalSize = size.value;
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        phone(s.key);
        await t.pumpWidget(ShadApp(key: UniqueKey(), theme: appTheme(), // Every screen but the tabs opens over another one, with a back arrow, as in the app.
            home: s.key.startsWith('Popup') || _roots.contains(s.key)
                ? s.value()
                : _Open((c) => pushScreen<void>(c, s.value())),
            builder: appBuilder));
        for (var i = 0; i < 4; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
          await t.pump(const Duration(milliseconds: 20));
        }
        if (s.key == 'Calendar rest day') {
          await t.tap(find.byKey(const ValueKey('day-2027-01-05')), warnIfMissed: false);
          for (var i = 0; i < 3; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
            await t.pump(const Duration(milliseconds: 20));
          }
        }
        if (s.key.startsWith('FoodStats ')) {
          await t.tap(find.text(s.key.endsWith('day') ? 'Day' : 'Month'));
          for (var i = 0; i < 4; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
            await t.pump(const Duration(milliseconds: 20));
          }
        }
        if (s.key == 'Popup edit weight') {
          // The rows are below the fold on small screens: the list builds them after a scroll.
          await t.drag(find.byType(ListView).last, const Offset(0, -2000));
          await t.pump(const Duration(milliseconds: 200));
        }
        if (s.key == 'Popup log weight' || s.key == 'Popup edit weight') {
          final open = s.key == 'Popup log weight'
              ? find.text('Log weight')
              : find.byIcon(LucideIcons.ellipsis).first;
          await t.tap(open, warnIfMissed: false);
          for (var i = 0; i < 3; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
            await t.pump(const Duration(milliseconds: 200));
          }
        }
        if (s.key == 'ScanFailed') {
          await t.tap(find.bySemanticsLabel('Take photo'));
          await t.pump();
          await t.pump(const Duration(milliseconds: 400));
          expect(find.text("Couldn't read the label"), findsOneWidget, reason: where);
        }
        if (typed[s.key] case final text?) {
          await t.enterText(find.byType(EditableText).first, text);
          await t.pump();
          if (s.key == 'MealPrompt unreadable') {
            // The button is below the fold on the small sizes.
            final check = find.text('Check reply');
            await t.scrollUntilVisible(check, 100, scrollable: find.byType(Scrollable).first);
            await Scrollable.ensureVisible(t.element(check), alignment: 0.5);
            await t.pump();
            await t.tap(check);
            await t.pump();
            expect(find.text('Copy prompt again', skipOffstage: false), findsOneWidget, reason: where);
          }
          final add = find.byIcon(LucideIcons.plus).hitTestable();
          if (s.key == 'FoodPicker results' && add.evaluate().isNotEmpty) {
            await t.tap(add.first);
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
          }
          await t.pump(const Duration(milliseconds: 400));
          await t.pump(const Duration(milliseconds: 400));
        }
      }
    }
    await t.pumpWidget(const SizedBox());
    FlutterError.onError = old;
    final report = found.entries.map((e) => '${e.key}  [${e.value.first}, ${e.value.length} cases]').join('\n');
    if (report.isNotEmpty) File('sizes-report-${name.split(' ').first}.txt').writeAsStringSync(report);
    expect(found, isEmpty, reason: report);
    await t.runAsync(app.close);
    await t.runAsync(fresh.close);
  }, timeout: const Timeout(Duration(minutes: 8)));
}

/// Opens a popup on the first frame.
class _Open extends StatefulWidget {
  const _Open(this.open);

  final Future<Object?> Function(BuildContext context) open;

  @override
  State<_Open> createState() => _OpenState();
}

class _OpenState extends State<_Open> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
