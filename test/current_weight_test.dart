import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class FakeClock implements Clock {
  @override
  DateTime now() => DateTime(2026, 12, 10, 7, 30);
}

// Worked by hand: 80 kg -> 1780 × 1.55 − 550 = 2209 kcal, 160 g protein.
// 70 kg -> 1680 × 1.55 − 550 = 2054 kcal, 140 g. 75 kg -> 1730 × 1.55 − 550 = 2131.5 kcal, 150 g.
Profile man(double kg, {Goal goal = Goal.lose, double? goalWeightKg}) => Profile(
    sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: kg, activity: ActivityLevel.moderate,
    goal: goal, rateKgPerWeek: 0.5, goalWeightKg: goalWeightKg);

void main() {
  late AppLayer app;

  AppLayer memoryApp() {
    final a = AppLayer(AppDatabase(NativeDatabase.memory()), clock: FakeClock());
    addTearDown(a.close);
    return a;
  }

  setUp(() async {
    app = memoryApp();
    await app.saveProfile(man(80));
  });

  Future<(int, int)> suggested([AppLayer? a]) async {
    final t = (await (a ?? app).targets.suggested())!;
    return (t.kcal, t.proteinG);
  }

  Future<List<(DateTime, double)>> entries() async =>
      [for (final e in await app.review.weightEntries()) (e.date, e.kg)];

  test('the profile weight counts until there is a Weight Entry', () async {
    expect(await suggested(), (2209, 160));
    await app.review.logWeight(70);
    expect(await suggested(), (2054, 140));
    expect(await app.calorieTarget(), 2054);
  });

  test('an older Weight Entry changes nothing', () async {
    await app.review.logWeight(70, date: DateTime(2026, 12, 9));
    await app.review.logWeight(90, date: DateTime(2026, 12, 1));
    expect(await suggested(), (2054, 140));
  });

  test('after the newest Weight Entry is deleted, the one before it counts, then the profile weight', () async {
    final first = await app.review.logWeight(75, date: DateTime(2026, 12, 8));
    final newest = await app.review.logWeight(70, date: DateTime(2026, 12, 9));
    await app.review.deleteWeight(newest);
    expect(await suggested(), (2132, 150));
    await app.review.deleteWeight(first);
    expect(await suggested(), (2209, 160));
  });

  test('a Calorie Target set by hand stays the same', () async {
    await app.targets.override(Target.kcal, 2000);
    await app.review.logWeight(70);
    final t = (await app.targets.today())!;
    expect((t.kcal, t.proteinG), (2000, 140));
  });

  test('a restored backup brings its Current Weight', () async {
    await app.review.logWeight(70);
    final other = memoryApp();
    await other.saveProfile(man(90));
    await other.targets.today();
    await other.backup.import(await app.backup.export());
    expect(await suggested(other), (2054, 140));
  });

  test('a profile edit with another weight logs one Weight Entry for today', () async {
    await app.editProfile(man(70, goal: Goal.gain));
    expect(await entries(), [(DateTime(2026, 12, 10), 70.0)]);
    expect((await app.profile())!.goal, Goal.gain);
    await app.editProfile(man(70));
    expect(await entries(), hasLength(1));
    expect(await suggested(), (2054, 140));
  });

  test('a wrong weight typed in a profile edit is undone by deleting its Weight Entry', () async {
    await app.editProfile(man(70));
    await app.review.deleteWeight((await app.review.weightEntries()).single.id);
    expect(await suggested(), (2209, 160));
  });

  test('a profile edit checks the Goal Weight against the new weight, and a refused one logs nothing', () async {
    await expectLater(app.editProfile(man(70, goalWeightKg: 75)), throwsArgumentError);
    expect(await entries(), isEmpty);
    await app.editProfile(man(85, goalWeightKg: 82));
    expect((await app.profile())!.goalWeightKg, 82);
    expect(await entries(), [(DateTime(2026, 12, 10), 85.0)]);
  });
}
