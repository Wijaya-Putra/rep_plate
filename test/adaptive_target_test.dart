import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class FakeClock implements Clock {
  FakeClock(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  late Food food;

  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: FakeClock(DateTime(2026, 12, 13, 19)));
    await app.saveProfile(const Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5));
    food = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
  });
  tearDown(() => app.close());

  // Window: 2026-11-30 .. 2026-12-13 (14 days). Each logged day is 2000 kcal.
  Future<void> logDays(int n) async {
    for (var i = 0; i < n; i++) {
      await app.foodLog.log(food, grams: 1000, at: DateTime(2026, 11, 30 + i, 12), slot: 0);
    }
  }

  Future<void> weigh(double start, double end) async {
    await app.review.logWeight(start, date: DateTime(2026, 11, 30));
    await app.review.logWeight(end, date: DateTime(2026, 12, 13));
  }

  test('suggests a target from intake and trend, and never changes it without confirmation', () async {
    await logDays(12); // 12 of 14 days = 86 %
    await weigh(80, 79); // trend -1 kg over 13 days
    final s = (await app.adaptiveTarget.suggestion())!;
    // use = 2000 + 7700 / 13 = 2592; lose 0.5 kg/week = -550 -> 2042
    expect(s.energyUse.round(), 2592);
    expect(s.kcal, 2042);
    // 79 kg is the Current Weight: 1770 × 1.55 − 550 = 2193.5
    expect((await app.targets.today())!.kcal, 2194); // unchanged
    await app.adaptiveTarget.confirm();
    expect((await app.targets.today())!.kcal, 2042);
    expect(await app.adaptiveTarget.suggestion(), isNull); // nothing left to suggest
  });

  test('rejecting keeps the target and hides the suggestion', () async {
    await logDays(12);
    await weigh(80, 79);
    await app.adaptiveTarget.reject();
    expect(await app.adaptiveTarget.suggestion(), isNull);
    expect((await app.targets.today())!.kcal, 2194);
  });

  test('no suggestion below 80 % logged days', () async {
    await logDays(11); // 79 %
    await weigh(80, 79);
    expect(await app.adaptiveTarget.suggestion(), isNull);
  });

  test('no suggestion before 14 days of weight trend', () async {
    await logDays(14);
    await app.review.logWeight(80, date: DateTime(2026, 12, 5));
    await app.review.logWeight(79, date: DateTime(2026, 12, 13));
    expect(await app.adaptiveTarget.suggestion(), isNull);
  });
}
