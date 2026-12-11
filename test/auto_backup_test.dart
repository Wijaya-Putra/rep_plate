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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // 2026-12-13 is a Sunday; the default review is Sunday 19:00.
  late FakeClock clock;
  late AppLayer app;
  late Directory dir;

  setUp(() async {
    clock = FakeClock(DateTime(2026, 12, 13, 19, 5));
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock);
    dir = await Directory.systemTemp.createTemp('rep_plate_backup');
    await app.review.logWeight(70, date: DateTime(2026, 12, 12));
  });
  tearDown(() async {
    await app.close();
    await dir.delete(recursive: true);
  });

  test('after the review a backup file lands in the folder and imports with the manual import', () async {
    await app.autoBackup.setFolder(dir.path);
    expect(await app.autoBackup.runIfDue(), isNull);
    final files = dir.listSync().whereType<File>().toList();
    expect(files, hasLength(1));

    final other = AppLayer(AppDatabase(NativeDatabase.memory()));
    await other.backup.import(await files.single.readAsString());
    expect((await other.review.weightEntries()).single.kg, 70);
    await other.close();
  });

  test('it writes once per review, then again after the next review', () async {
    await app.autoBackup.setFolder(dir.path);
    await app.autoBackup.runIfDue();
    clock.time = DateTime(2026, 12, 14, 8);
    await app.autoBackup.runIfDue();
    expect(dir.listSync(), hasLength(1));
    clock.time = DateTime(2026, 12, 20, 19, 1);
    await app.autoBackup.runIfDue();
    expect(dir.listSync(), hasLength(2));
  });

  test('without a chosen folder nothing happens', () async {
    expect(await app.autoBackup.runIfDue(), isNull);
  });

  test('a missing folder gives a warning, keeps the data, and retries later', () async {
    final gone = '${dir.path}${Platform.pathSeparator}gone';
    await app.autoBackup.setFolder(gone);
    expect(await app.autoBackup.runIfDue(), contains('backup'));
    expect(await app.autoBackup.runIfDue(), contains('backup')); // warns again until fixed
    expect((await app.review.weightEntries()), hasLength(1));
    await Directory(gone).create();
    expect(await app.autoBackup.runIfDue(), isNull);
    expect(Directory(gone).listSync(), hasLength(1));
  });
}
