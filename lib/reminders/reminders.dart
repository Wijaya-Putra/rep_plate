import '../review/clock.dart';
import '../settings.dart';

/// The notifications of the two reminders: food has two times a day, weight one time a week.
/// The Android notification ids come from the index: append new values, never reorder.
enum Reminder { foodFirst, foodSecond, weight }

/// Shows the reminders. The real one uses Android alarms; tests replace it with a fake.
abstract interface class ReminderNotifier {
  /// Notifies at [at], then at the same time every day (food) or every week (weight).
  Future<void> schedule(Reminder reminder, DateTime at);
  Future<void> cancel(Reminder reminder);
}

class NoReminderNotifier implements ReminderNotifier {
  const NoReminderNotifier();
  @override
  Future<void> schedule(Reminder reminder, DateTime at) async {}
  @override
  Future<void> cancel(Reminder reminder) async {}
}

/// Keeps the notifications in step with the settings. They fire even if the user already logged.
class Reminders {
  Reminders(this._notifier, this._clock, this._settings);

  final ReminderNotifier _notifier;
  final Clock _clock;
  final Settings _settings;

  /// Plans or cancels every reminder. Call at app start and after the settings change.
  Future<void> schedule() async {
    final s = await _settings.read();
    await _plan(Reminder.foodFirst, s.foodReminderOn, s.foodReminderMinute1);
    await _plan(Reminder.foodSecond, s.foodReminderOn, s.foodReminderMinute2);
    await _plan(Reminder.weight, s.weightReminderOn, s.weightReminderMinute, s.weightReminderDay);
  }

  Future<void> _plan(Reminder reminder, bool on, int minute, [int? weekday]) =>
      on ? _notifier.schedule(reminder, _next(minute, weekday)) : _notifier.cancel(reminder);

  /// The first moment after now at [minute] after midnight, on [weekday] if given.
  DateTime _next(int minute, int? weekday) {
    final now = _clock.now();
    DateTime at(int days) => DateTime(now.year, now.month, now.day + days, minute ~/ 60, minute % 60);
    final days = weekday == null ? 0 : (weekday - now.weekday + 7) % 7;
    return at(days).isAfter(now) ? at(days) : at(days + (weekday == null ? 1 : 7));
  }
}
