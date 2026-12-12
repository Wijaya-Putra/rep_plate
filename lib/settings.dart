import 'package:drift/drift.dart';

import 'database.dart';

/// The app options. [defaultRest] zero means no rest timer. [weekStartDay] and [weightReminderDay] are
/// DateTime.monday..sunday (1..7). Reminder times are minutes after midnight.
class AppSettings {
  const AppSettings(
      {required this.defaultRest,
      required this.keepScreenOn,
      required this.vibrateOnRestEnd,
      required this.weekStartDay,
      required this.foodReminderOn,
      required this.foodReminderMinute1,
      required this.foodReminderMinute2,
      required this.weightReminderOn,
      required this.weightReminderDay,
      required this.weightReminderMinute});

  final Duration defaultRest;
  final bool keepScreenOn, vibrateOnRestEnd;
  final int weekStartDay;
  final bool foodReminderOn, weightReminderOn;
  final int foodReminderMinute1, foodReminderMinute2, weightReminderDay, weightReminderMinute;
}

/// Reads and saves the app options. Nothing saved means the default of each column.
class Settings {
  Settings(this._db, this._changed);

  final AppDatabase _db;
  final Future<void> Function() _changed;

  Future<AppSettings> read() async {
    final s = await _db.select(_db.appSettingsRows).getSingleOrNull();
    final week = await _db.select(_db.reviewSettingsRows).getSingleOrNull();
    return AppSettings(
      defaultRest: Duration(seconds: s?.defaultRestSeconds ?? 90),
      keepScreenOn: s?.keepScreenOn ?? true,
      vibrateOnRestEnd: s?.vibrateOnRestEnd ?? true,
      weekStartDay: week?.weekStartDay ?? DateTime.monday,
      foodReminderOn: s?.foodReminderOn ?? false,
      foodReminderMinute1: s?.foodReminderMinute1 ?? 12 * 60 + 30,
      foodReminderMinute2: s?.foodReminderMinute2 ?? 19 * 60 + 30,
      weightReminderOn: s?.weightReminderOn ?? false,
      weightReminderDay: s?.weightReminderDay ?? DateTime.monday,
      weightReminderMinute: s?.weightReminderMinute ?? 7 * 60,
    );
  }

  /// Saves the given options; the others stay.
  Future<void> save(
      {Duration? defaultRest,
      bool? keepScreenOn,
      bool? vibrateOnRestEnd,
      int? weekStartDay,
      bool? foodReminderOn,
      int? foodReminderMinute1,
      int? foodReminderMinute2,
      bool? weightReminderOn,
      int? weightReminderDay,
      int? weightReminderMinute}) async {
    await _db.transaction(() async {
      await _db.into(_db.appSettingsRows).insertOnConflictUpdate(AppSettingsRowsCompanion.insert(
          id: const Value(1),
          defaultRestSeconds: Value.absentIfNull(defaultRest?.inSeconds),
          keepScreenOn: Value.absentIfNull(keepScreenOn),
          vibrateOnRestEnd: Value.absentIfNull(vibrateOnRestEnd),
          foodReminderOn: Value.absentIfNull(foodReminderOn),
          foodReminderMinute1: Value.absentIfNull(foodReminderMinute1),
          foodReminderMinute2: Value.absentIfNull(foodReminderMinute2),
          weightReminderOn: Value.absentIfNull(weightReminderOn),
          weightReminderDay: Value.absentIfNull(weightReminderDay),
          weightReminderMinute: Value.absentIfNull(weightReminderMinute)));
      if (weekStartDay != null) {
        await _db.into(_db.reviewSettingsRows).insertOnConflictUpdate(
            ReviewSettingsRowsCompanion.insert(id: const Value(1), weekStartDay: Value(weekStartDay)));
      }
    });
    await _changed();
  }
}
