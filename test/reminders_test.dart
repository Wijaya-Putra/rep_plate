import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

import 'rest_timer_test.dart' show FakeClock;

class FakeReminders implements ReminderNotifier {
  /// Planned first notification per reminder; a cancel removes it.
  final planned = <Reminder, DateTime>{};
  final cancelled = <Reminder>{};
  @override
  Future<void> schedule(Reminder reminder, DateTime at) async {
    planned[reminder] = at;
    cancelled.remove(reminder);
  }

  @override
  Future<void> cancel(Reminder reminder) async {
    planned.remove(reminder);
    cancelled.add(reminder);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeClock clock;
  late FakeReminders notifier;
  late AppLayer app;

  setUp(() {
    clock = FakeClock(DateTime(2026, 12, 10, 18)); // Thursday
    notifier = FakeReminders();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock, reminderNotifier: notifier);
  });
  tearDown(() => app.close());

  test('both reminders are off by default, at 12:30 and 19:30, and Mondays at 07:00', () async {
    final s = await app.settings.read();
    expect((s.foodReminderOn, s.foodReminderMinute1, s.foodReminderMinute2), (false, 750, 1170));
    expect((s.weightReminderOn, s.weightReminderDay, s.weightReminderMinute), (false, DateTime.monday, 420));
    await app.reminders.schedule();
    expect(notifier.planned, isEmpty);
    expect(notifier.cancelled, Reminder.values.toSet());
  });

  test('turning a reminder on plans its next times; off cancels them', () async {
    await app.settings.save(foodReminderOn: true);
    expect(notifier.planned, {
      Reminder.foodFirst: DateTime(2026, 12, 11, 12, 30), // today's 12:30 is past
      Reminder.foodSecond: DateTime(2026, 12, 10, 19, 30),
    });
    await app.settings.save(weightReminderOn: true);
    expect(notifier.planned[Reminder.weight], DateTime(2026, 12, 14, 7));
    await app.settings.save(foodReminderOn: false);
    expect(notifier.planned.keys, [Reminder.weight]);
    expect(notifier.cancelled, {Reminder.foodFirst, Reminder.foodSecond});
  });

  test('a new time or day moves the planned notification', () async {
    await app.settings.save(foodReminderOn: true, weightReminderOn: true);
    await app.settings.save(foodReminderMinute1: 20 * 60, foodReminderMinute2: 8 * 60 + 5);
    await app.settings.save(weightReminderDay: DateTime.thursday);
    expect(notifier.planned, {
      Reminder.foodFirst: DateTime(2026, 12, 10, 20),
      Reminder.foodSecond: DateTime(2026, 12, 11, 8, 5),
      Reminder.weight: DateTime(2026, 12, 17, 7), // this Thursday 07:00 is past
    });
    await app.settings.save(weightReminderMinute: 21 * 60);
    expect(notifier.planned[Reminder.weight], DateTime(2026, 12, 10, 21));
  });

  test('logging does not remove a reminder', () async {
    await app.settings.save(weightReminderOn: true);
    await app.review.logWeight(80, date: clock.time);
    await app.reminders.schedule();
    expect(notifier.planned[Reminder.weight], DateTime(2026, 12, 14, 7));
  });

  test('a restore plans the reminders of the backup; an old backup turns them off; Delete data keeps them', () async {
    await app.settings.save(foodReminderOn: true, foodReminderMinute1: 6 * 60);
    await app.dataDeletion.deleteAll();
    final backup = await app.backup.export();

    final other = FakeReminders();
    final restored = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock, reminderNotifier: other);
    addTearDown(restored.close);
    await restored.backup.import(backup);
    expect(other.planned[Reminder.foodFirst], DateTime(2026, 12, 11, 6));

    await restored.backup.import('{"app":"rep_plate","schemaVersion":11,"tables":{}}');
    expect(other.planned, isEmpty);
  });
}
