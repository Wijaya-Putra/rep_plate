import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/design.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/targets_screen.dart';

// 80 kg -> 2209 kcal, 78.4 kg -> 1764 × 1.55 − 550 = 2184 kcal, 70 kg -> 2054 kcal (worked by hand).
const man80 = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
    activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5);

void main() {
  late AppLayer app;

  Future<void> settle(WidgetTester tester) async {
    // Queries that a frame starts need real time before the next step.
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> setUpApp(WidgetTester tester, List<(double, DateTime)> weights) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      await app.saveProfile(man80);
      for (final (kg, date) in weights) {
        await app.review.logWeight(kg, date: date);
      }
    });
  }

  Future<void> open(WidgetTester tester, [List<(double, DateTime)> weights = const []]) async {
    await setUpApp(tester, weights);
    await tester.pumpWidget(ShadApp(home: ProfileScreen(app: app, initial: man80)));
    await settle(tester);
  }

  Finder field(String label) =>
      find.descendant(of: find.widgetWithText(ShadInputFormField, label), matching: find.byType(EditableText));
  String weightText(WidgetTester tester) => tester.widget<EditableText>(field('Weight')).controller.text;

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await settle(tester);
  }

  Future<List<double>> weights(WidgetTester tester) async =>
      [for (final e in (await tester.runAsync(app.review.weightEntries))!) e.kg];

  final past = DateTime(2026, 1, 5);

  testWidgets('shows the Current Weight, and Save without a change logs nothing', (tester) async {
    await open(tester, [(78.4, past)]);
    expect(weightText(tester), '78.4');
    expect(find.text('2,184 kcal'), findsOneWidget);
    await tester.enterText(field('Age'), '30');
    await save(tester);
    expect(await weights(tester), [78.4]);
    expect(await tester.runAsync(app.calorieTarget), 2184);
  });

  testWidgets('a long decimal that the user did not touch logs nothing', (tester) async {
    await open(tester, [(78.43333333333334, past)]);
    await save(tester);
    expect(await weights(tester), [78.43333333333334]);
  });

  testWidgets('the same weight typed another way logs nothing', (tester) async {
    await open(tester, [(78.4, past)]);
    await tester.enterText(field('Weight'), '78,40');
    await save(tester);
    expect(await weights(tester), [78.4]);
  });

  testWidgets('a new weight logs one Weight Entry for today, and the preview was right', (tester) async {
    await open(tester, [(78.4, past)]);
    await tester.enterText(field('Weight'), '70');
    await tester.pump();
    expect(find.text('2,054 kcal'), findsOneWidget);
    await save(tester);
    final entries = (await tester.runAsync(app.review.weightEntries))!;
    final now = DateTime.now();
    expect([for (final e in entries) (e.date, e.kg)], [(past, 78.4), (DateTime(now.year, now.month, now.day), 70.0)]);
    expect(await tester.runAsync(app.calorieTarget), 2054);
  });

  testWidgets('without a Weight Entry, the profile weight shows and a change logs the first one', (tester) async {
    await open(tester);
    expect(weightText(tester), '80');
    await tester.enterText(field('Weight'), '70');
    await save(tester);
    expect(await weights(tester), [70]);
  });

  testWidgets('the Goal Weight check uses the typed weight', (tester) async {
    await open(tester, [(78.4, past)]);
    await tester.enterText(field('Weight'), '70');
    await tester.enterText(field('Goal Weight (optional)'), '75');
    await save(tester);
    expect(find.text('For Lose, Goal Weight must be below your weight of 70 kg'), findsOneWidget);
    expect(await weights(tester), [78.4]);

    await tester.enterText(field('Weight'), '85');
    await tester.enterText(field('Goal Weight (optional)'), '82');
    await save(tester);
    expect(await weights(tester), [78.4, 85]);
    expect((await tester.runAsync(app.profile))!.goalWeightKg, 82);
  });

  testWidgets('the preview keeps a Calorie Target that is set by hand', (tester) async {
    await setUpApp(tester, []);
    await tester.runAsync(() => app.targets.override(Target.kcal, 2000));
    await tester.pumpWidget(ShadApp(home: ProfileScreen(app: app, initial: man80)));
    await settle(tester);
    await tester.enterText(field('Weight'), '70');
    await tester.pump();
    expect(find.text('2,000 kcal'), findsOneWidget);
    await save(tester);
    expect(await tester.runAsync(app.calorieTarget), 2000);
  });

  testWidgets('the Profile tab follows a Weight Entry', (tester) async {
    await setUpApp(tester, []);
    await tester.pumpWidget(RepPlateApp(app: app));
    await settle(tester);
    await tester.tap(find.text('Profile'));
    await settle(tester);
    expect(find.text('2,209 kcal per day · 80 kg now'), findsOneWidget);
    await tester.runAsync(() => app.review.logWeight(70));
    await settle(tester);
    expect(find.text('2,054 kcal per day · 70 kg now'), findsOneWidget);
  });

  testWidgets('the Calorie Target screen says what happens to the macros', (tester) async {
    await setUpApp(tester, [(70, past)]);
    await tester.pumpWidget(ShadApp(home: TargetsScreen(app: app)));
    await settle(tester);
    expect(find.text('Protein stays the same. Fat and carbs follow your calories.'), findsOneWidget);
    expect(find.text('140 g'), findsOneWidget);
    expect(find.byType(EditableText), findsOneWidget, reason: 'only the Calorie Target has a field');
  });


  testWidgets('Activity level looks like the other fields', (tester) async {
    await setUpApp(tester, []);
    await tester.pumpWidget(ShadApp(theme: appTheme(), home: ProfileScreen(app: app, initial: man80)));
    await settle(tester);
    final select = find.descendant(of: find.byType(ShadSelect<ActivityLevel>), matching: find.byType(ShadDecorator)).first;
    final input = find.descendant(of: find.widgetWithText(ShadInputFormField, 'Age'), matching: find.byType(ShadInput));
    final box = find.descendant(of: input, matching: find.byType(ShadDecorator)).first;
    expect(tester.getRect(select).height, tester.getRect(box).height);
    expect(tester.widget<ShadDecorator>(select).decoration?.color, AppColors.card);
  });
}
