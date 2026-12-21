import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

import 'rest_timer_test.dart' show FakeClock, FakeNotifier;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer app;
  final clock = FakeClock(DateTime(2026, 12, 10, 18));
  late FakeNotifier notifier;
  setUp(() {
    notifier = FakeNotifier();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock, restNotifier: notifier);
  });
  tearDown(() => app.close());

  Future<(int, bool, RestEndAlert, int)> read(AppLayer app) async {
    final s = await app.settings.read();
    return (s.defaultRest.inSeconds, s.keepScreenOn, s.restEndAlert, s.weekStartDay);
  }

  test('defaults: rest 1:30, screen on, Soft sound, Monday', () async {
    expect(await read(app), (90, true, RestEndAlert.softSound, DateTime.monday));
  });

  test('Add Calories Burnt to calories left is on by default; other saves and a backup keep it', () async {
    expect((await app.settings.read()).addBurntToLeft, isTrue);
    await app.settings.save(addBurntToLeft: false);
    await app.settings.save(keepScreenOn: false);
    expect((await app.settings.read()).addBurntToLeft, isFalse);

    final restored = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(restored.close);
    await restored.backup.import(await app.backup.export());
    expect((await restored.settings.read()).addBurntToLeft, isFalse);
  });

  test('a stored Rest end alert index that does not exist reads as Soft sound', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final other = AppLayer(db);
    addTearDown(other.close);
    for (final bad in [-1, 99]) {
      await db.into(db.appSettingsRows).insertOnConflictUpdate(
          AppSettingsRowsCompanion.insert(id: const Value(1), restEndAlert: Value(bad)));
      expect((await other.settings.read()).restEndAlert, RestEndAlert.softSound);
    }
  });

  test('a save changes only the given options and notifies', () async {
    var notified = 0;
    app.addListener(() => notified++);
    await app.settings.save(restEndAlert: RestEndAlert.off);
    await app.settings.save(defaultRest: const Duration(minutes: 2));
    await app.settings.save(weekStartDay: DateTime.sunday);
    expect(await read(app), (120, true, RestEndAlert.off, DateTime.sunday));
    expect(notified, 3);
    await app.settings.save(keepScreenOn: false);
    expect(await read(app), (120, false, RestEndAlert.off, DateTime.sunday));
  });

  test('a new rest timer uses the saved default; off starts no timer', () async {
    await app.settings.save(defaultRest: const Duration(minutes: 3));
    await app.restTimer.start();
    expect(app.restTimer.remaining, const Duration(minutes: 3));
    await app.settings.save(defaultRest: Duration.zero);
    await app.restTimer.start();
    expect(app.restTimer.remaining, isNull);
    expect(notifier.scheduled, isNull);
  });

  test('the end of rest alerts with the chosen Rest end alert', () async {
    await app.restTimer.start();
    expect(notifier.alert, RestEndAlert.softSound);
    for (final a in RestEndAlert.values) {
      await app.settings.save(restEndAlert: a);
      await app.restTimer.start();
      expect(notifier.alert, a);
    }
  });

  test('the first day of the week and the Weekly Review options do not overwrite each other', () async {
    await app.weeklyReview.saveSettings(const ReviewSettings(reviewDay: DateTime.friday, hour: 8));
    await app.settings.save(weekStartDay: DateTime.sunday);
    expect((await app.weeklyReview.settings()).reviewDay, DateTime.friday);
    await app.weeklyReview.saveSettings(const ReviewSettings(reviewDay: DateTime.tuesday));
    expect((await app.settings.read()).weekStartDay, DateTime.sunday);
  });

  test('week food stats and weekly Volume start on the first day of the week', () async {
    await app.settings.save(weekStartDay: DateTime.sunday);
    final days = await app.foodLog.kcalByDay(FoodPeriod.week, DateTime(2026, 12, 9)); // Wednesday
    expect((days.first.$1, days.last.$1), (DateTime(2026, 12, 6), DateTime(2026, 12, 12)));

    final bench = await app.training.createExercise(name: 'Bench', type: ExerciseType.weightReps);
    clock.time = DateTime(2026, 12, 6, 9); // Sunday
    final w = await app.workoutLog.startWorkout();
    await app.workoutLog.tickSet(
        await app.workoutLog.addSet(await app.workoutLog.addExercise(w, bench.id), weightKg: 80, reps: 5));
    await app.workoutLog.finishWorkout(w);
    Future<List<double>> volume() =>
        app.trainingStats.weeklySeries(WeekMeasure.volume, now: DateTime(2026, 12, 9), weeks: 2);
    expect(await volume(), [0, 400]);
    await app.settings.save(weekStartDay: DateTime.monday);
    expect(await volume(), [400, 0]);
  });

  test('backup restores the settings; Delete data keeps them', () async {
    await app.settings.save(
        defaultRest: const Duration(minutes: 2), keepScreenOn: false, restEndAlert: RestEndAlert.off, weekStartDay: DateTime.saturday);
    await app.dataDeletion.deleteAll();
    final other = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(other.close);
    await other.backup.import(await app.backup.export());
    expect(await read(other), (120, false, RestEndAlert.off, DateTime.saturday));
  });
}
