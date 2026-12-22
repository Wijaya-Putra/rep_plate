import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/weekly_review_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FakeClock implements Clock {
  FakeClock(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  late FakeClock clock;

  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock = FakeClock(DateTime(2026, 12, 13, 19)));
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
  });
  tearDown(() => app.close());

  test('the coach prompt holds the Goal and every number of the Weekly Review', () async {
    final food = await app.nutrition.addFood('Rice', FoodSource.label,
        {Nutrient.energyKcal: 130, Nutrient.proteinG: 2.7, Nutrient.ironMg: 1});
    await app.foodLog.log(food, grams: 200, at: DateTime(2026, 12, 7, 12), slot: 0);
    await app.review.logWeight(82.0, date: DateTime(2026, 12, 6));
    await app.review.logWeight(80.0, date: DateTime(2026, 12, 13));

    final r = await app.weeklyReview.current();
    final p = await app.coachPrompt.text(await app.weeklyReview.current());

    expect(p, contains('lose'));
    expect(p, contains('0.5 kg per week'));
    expect(p, contains('2026-12-07'));
    for (final v in [
      '${r.workouts}', '${r.volumeKg.round()} kg', '${r.loggedDays}', '${r.calorieTarget} kcal',
      '${(r.highAccuracyShare! * 100).round()} %', '${r.trendChangeKg!.toStringAsFixed(1)} kg',
    ]) {
      expect(p, contains(v));
    }
    for (final e in r.averages.entries) {
      expect(p, contains('${e.key.label}: ${e.value.toStringAsFixed(1)} ${e.key.unit}'));
    }
  });

  test('it holds the Goal Weight, or says it is not set', () async {
    expect(await app.coachPrompt.text(await app.weeklyReview.current()), contains('Goal Weight: not set\n'));
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5, goalWeightKg: 75));
    expect(await app.coachPrompt.text(await app.weeklyReview.current()), contains('Goal Weight: 75.0 kg\n'));
  });

  test('an empty week says N/A and still prompts', () async {
    final p = await app.coachPrompt.text(await app.weeklyReview.current());
    expect(p, contains('N/A'));
    expect(p, contains('Workouts: 0'));
    expect(p, contains('Skipped Meal Slots: 0\n'));
  });
  test('it asks for next steps', () async {
    final p = await app.coachPrompt.text(await app.weeklyReview.current());
    expect(p, contains('Suggest my next steps for next week'));
  });

  test('it holds the skipped Meal Slots of the week with their days', () async {
    const breakfast = 0, dinner = 2;
    await app.foodLog.skip(DateTime(2026, 12, 9), breakfast);
    await app.foodLog.skip(DateTime(2026, 12, 8), breakfast);
    await app.foodLog.skip(DateTime(2026, 12, 7), dinner);
    await app.foodLog.skip(DateTime(2026, 12, 6), dinner); // the week before: out
    final p = await app.coachPrompt.text(await app.weeklyReview.current());
    expect(p, contains('Skipped Meal Slots: 3 (on purpose, not forgotten)\n'
        '- Breakfast × 2: 2026-12-08, 2026-12-09\n- Dinner × 1: 2026-12-07\n'));
  });

  testWidgets('Copy prompt is in view and copies the prompt of the week on the screen', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'Clipboard.setData') copied.add((c.arguments as Map)['text'] as String);
      return null;
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(ShadApp(home: WeeklyReviewScreen(app: app)));
    await settle();
    expect(find.text('Week of 7 Dec 2026'), findsOneWidget);
    expect(find.text('Copy prompt').hitTestable(), findsOneWidget);
    expect(copied, isEmpty);
    // The card from the board: what the prompt is for, and the start of it.
    await tester.scrollUntilVisible(find.text('Next steps from an AI'), 200);
    expect(find.textContaining('Nothing leaves your phone until you paste it.'), findsOneWidget);
    expect(find.textContaining('You are my fitness and nutrition coach.'), findsOneWidget);

    clock.time = DateTime(2026, 12, 20, 19); // the next review comes due while the screen stays open
    await tester.tap(find.text('Copy prompt'));
    await settle();
    expect(copied.single, contains('Week starting 2026-12-07'));
    expect(copied.single, contains('next steps'));
    expect(find.text('Prompt copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6)); // the toast
  });
}
