import 'dart:io';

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

AppLayer memoryApp([DateTime? now]) =>
    AppLayer(AppDatabase(NativeDatabase.memory()), clock: FakeClock(now ?? DateTime(2026, 12, 10, 7, 30)));

void main() {
  test('a Weight Entry logged without a date goes on today', () async {
    final app = memoryApp(DateTime(2026, 12, 10, 7, 30));
    await app.review.logWeight(81.4);
    final entries = await app.review.weightEntries();
    expect(entries.single.date, DateTime(2026, 12, 10));
    expect(entries.single.kg, 81.4);
    await app.close();
  });

  test('the user can edit and delete Weight Entries', () async {
    final app = memoryApp();
    final wrong = await app.review.logWeight(18.4, date: DateTime(2026, 12, 9));
    await app.review.logWeight(81.0, date: DateTime(2026, 12, 10));
    await app.review.editWeight(wrong, kg: 81.4, date: DateTime(2026, 12, 8));
    expect([for (final e in await app.review.weightEntries()) (e.date, e.kg)],
        [(DateTime(2026, 12, 8), 81.4), (DateTime(2026, 12, 10), 81.0)]);

    await app.review.deleteWeight(wrong);
    expect([for (final e in await app.review.weightEntries()) e.kg], [81.0]);
    await app.close();
  });

  test('a schema v1 database keeps its profile and gains Weight Entries', () async {
    final dir = await Directory.systemTemp.createTemp('rep_plate');
    final file = File('${dir.path}/db.sqlite');
    const profile = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5);
    final first = AppLayer(AppDatabase(NativeDatabase(file)));
    await first.saveProfile(profile);
    await first.close();

    // Turn the file back into what a v1 phone has: no weight table, user_version 1.
    final upgraded = AppLayer(
        AppDatabase(NativeDatabase(file, setup: (db) {
          db.execute('DROP TABLE weight_entries');
          db.execute('PRAGMA user_version = 1');
        })),
        clock: FakeClock(DateTime(2026, 12, 10)));
    expect(await upgraded.profile(), profile);
    await upgraded.review.logWeight(80.0);
    expect((await upgraded.review.weightEntries()).single.kg, 80.0);
    await upgraded.close();
    await dir.delete(recursive: true);
  });

  test('no trend before any Weight Entry', () async {
    final app = memoryApp();
    expect(await app.review.weightTrend(), isEmpty);
    await app.close();
  });

  // Each trend point averages the entries of the 7 days that end on its date.
  test('the trend is the 7-day average, not single days', () async {
    final app = memoryApp();
    await app.review.logWeight(82.0, date: DateTime(2026, 12, 1));
    await app.review.logWeight(81.0, date: DateTime(2026, 12, 2));
    await app.review.logWeight(81.6, date: DateTime(2026, 12, 4));
    await app.review.logWeight(80.0, date: DateTime(2026, 12, 8)); // Dec 1 leaves the window
    final trend = await app.review.weightTrend();
    expect([for (final p in trend) p.date],
        [DateTime(2026, 12, 1), DateTime(2026, 12, 2), DateTime(2026, 12, 4), DateTime(2026, 12, 8)]);
    expect(trend[0].kg, closeTo(82.0, 1e-9));
    expect(trend[1].kg, closeTo(81.5, 1e-9)); // (82 + 81) / 2
    expect(trend[2].kg, closeTo(81.533333, 1e-6)); // (82 + 81 + 81.6) / 3
    expect(trend[3].kg, closeTo(80.866667, 1e-6)); // (81 + 81.6 + 80) / 3
    await app.close();
  });
}
