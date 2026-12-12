import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

AppLayer memoryApp() => AppLayer(AppDatabase(NativeDatabase.memory()));

const profile = Profile(sex: Sex.female, ageYears: 25, heightCm: 165, weightKg: 60.5,
    activity: ActivityLevel.active, goal: Goal.gain, rateKgPerWeek: 0.25);
final lunchTime = DateTime(2026, 12, 10, 12, 30);

Future<void> fill(AppLayer app) async {
  await app.saveProfile(profile);
  await app.review.logWeight(60.5, date: DateTime(2026, 12, 9));
  await app.review.logWeight(60.2, date: DateTime(2026, 12, 10));
  final rice = await app.nutrition.addFood('Nasi putih', FoodSource.label,
      {Nutrient.energyKcal: 180, Nutrient.proteinG: 3});
  final supper = await app.foodLog.addMealSlot('Supper');
  await app.foodLog.log(rice, grams: 150, at: lunchTime, slot: supper);
  final workout = await app.workoutLog.startWorkout();
  final squat = await app.workoutLog.addExercise(workout, (await app.training.exercises()).first.id);
  await app.workoutLog.addSet(squat, weightKg: 60, reps: 5);
  await app.workoutLog.finishWorkout(workout, tickAll: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLayer source;
  late AppLayer target;
  setUp(() {
    source = memoryApp();
    target = memoryApp();
  });
  tearDown(() async {
    await source.close();
    await target.close();
  });

  test('export then import restores every record and replaces the old data', () async {
    await fill(source);
    await target.review.logWeight(99, date: DateTime(2020));

    await target.backup.import(await source.backup.export());

    expect(await target.profile(), profile);
    expect([for (final w in await target.review.weightEntries()) w.kg], unorderedEquals([60.5, 60.2]));
    final entry = (await target.foodLog.entries(DateTime(2026, 12, 10))).single;
    expect((entry.foodName, entry.grams, entry.at), ('Nasi putih', 150, lunchTime));
    // The backup replaces the seeded default Meal Slots: no duplicates.
    expect([for (final s in await target.foodLog.mealSlots()) s.name],
        ['Breakfast', 'Lunch', 'Dinner', 'Snack', 'Supper']);
    expect((await target.nutrition.foods()).single.per100g[Nutrient.energyKcal], 180);
    expect((await target.workoutLog.pastWorkouts()).single.exercises.single.sets.single.reps, 5);
    // Every table, also ones this test does not know about.
    expect(await target.backup.export(), await source.backup.export());
  });

  test('a reminder that cannot be rescheduled does not fail a finished import', () async {
    await fill(source);
    final phone = AppLayer(AppDatabase(NativeDatabase.memory()), reminderNotifier: _BrokenReminders());
    addTearDown(phone.close);

    await phone.backup.import(await source.backup.export());

    expect(await phone.profile(), profile);
  });

  test('a backup from a newer schema version is refused and changes nothing', () async {
    await fill(target);
    final before = await target.backup.export();
    final newer = jsonDecode(await source.backup.export()) as Map<String, dynamic>;
    newer['schemaVersion'] = (newer['schemaVersion'] as int) + 1;

    await expectLater(target.backup.import(jsonEncode(newer)), throwsA(isA<BackupException>()));
    expect(await target.backup.export(), before);
  });

  test('a broken backup leaves the old data in place', () async {
    await fill(source);
    await fill(target);
    final before = await target.backup.export();
    final broken = jsonDecode(await source.backup.export()) as Map<String, dynamic>;
    // The last table fails after the earlier tables are already replaced.
    final tables = broken['tables'] as Map<String, dynamic>;
    tables[tables.keys.last] = [
      {'no_such_column': 1}
    ];

    await expectLater(target.backup.import(jsonEncode(broken)), throwsA(anything));
    expect(await target.backup.export(), before);
  });

  test('a file that is not a backup is refused', () async {
    await fill(target);
    final before = await target.backup.export();
    await expectLater(target.backup.import('hello'), throwsA(isA<BackupException>()));
    expect(await target.backup.export(), before);
  });

  test('reading a backup shows its date and record counts and changes nothing', () async {
    final dated = AppLayer(AppDatabase(NativeDatabase.memory()), clock: _Clock());
    addTearDown(dated.close);
    await fill(dated);

    final info = target.backup.read(await dated.backup.export());

    expect(info, (savedOn: DateTime(2026, 12, 1), foodEntries: 1, workouts: 1, weightEntries: 2));
    expect(await target.review.weightEntries(), isEmpty);
  });

  test('a backup from before the date was stored reads without a date', () async {
    final old = jsonDecode(await source.backup.export()) as Map<String, dynamic>..remove('savedOn');
    expect(target.backup.read(jsonEncode(old)).savedOn, isNull);
  });

  test('reading a file that is not a backup is refused', () {
    for (final bad in ['hello', '[]', '{"app":"rep_plate","schemaVersion":1}']) {
      expect(() => target.backup.read(bad), throwsA(isA<BackupException>()));
    }
  });
}

class _BrokenReminders implements ReminderNotifier {
  @override
  Future<void> schedule(Reminder reminder, DateTime at) async => throw StateError('no notifications');
  @override
  Future<void> cancel(Reminder reminder) async => throw StateError('no notifications');
}

class _Clock implements Clock {
  @override
  DateTime now() => DateTime(2026, 12, 1, 9);
}
