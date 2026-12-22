import 'package:drift/drift.dart';

import 'database.dart';
import 'eating_window/eating_window.dart';

/// What happens when a rest ends. Stored by index: append, never reorder.
enum RestEndAlert {
  off('Off'),
  vibrate('Vibrate'),
  softSound('Soft sound'),
  alarmSound('Alarm sound');

  const RestEndAlert(this.label);
  final String label;
}

/// The Sugar Target until the user changes it, in grams.
const defaultSugarTargetG = 50;

/// The app options. [defaultRest] zero means no rest timer. [weekStartDay] and [weightReminderDay] are
/// DateTime.monday..sunday (1..7). Reminder times are minutes after midnight.
class AppSettings {
  const AppSettings(
      {required this.defaultRest,
      required this.keepScreenOn,
      required this.restEndAlert,
      required this.weekStartDay,
      required this.foodReminderOn,
      required this.foodReminderMinute1,
      required this.foodReminderMinute2,
      required this.weightReminderOn,
      required this.weightReminderDay,
      required this.weightReminderMinute,
      required this.eatingWindowOn,
      required this.eatingWindow,
      required this.addBurntToLeft,
      required this.sugarTargetG});

  final Duration defaultRest;
  final bool keepScreenOn;
  final RestEndAlert restEndAlert;
  final int weekStartDay;
  final bool foodReminderOn, weightReminderOn;
  final bool eatingWindowOn;
  final EatingWindow eatingWindow;

  /// "Add Calories Burnt to calories left". Use [caloriesLeft], so every screen shows the same calories left.
  final bool addBurntToLeft;
  /// Daily limit for sugar, in grams.
  final int sugarTargetG;
  final int foodReminderMinute1, foodReminderMinute2, weightReminderDay, weightReminderMinute;

  /// The kcal of a day with the Calorie Target [target]: the target, plus the [burnt] kcal when they add to it.
  double caloriesAvailable(int target, {required double burnt}) => target + (addBurntToLeft ? burnt : 0);

  /// The calories left of a day; below zero when the day is over.
  double caloriesLeft(int target, {required double burnt, required double eaten}) =>
      caloriesAvailable(target, burnt: burnt) - eaten;

  /// The one rule for a day on target: its [caloriesLeft] are not below zero.
  bool isOnTarget(int target, {required double burnt, required double eaten}) =>
      caloriesLeft(target, burnt: burnt, eaten: eaten) >= 0;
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
      restEndAlert: RestEndAlert.values.where((a) => a.index == s?.restEndAlert).firstOrNull ?? RestEndAlert.softSound,
      weekStartDay: week?.weekStartDay ?? DateTime.monday,
      foodReminderOn: s?.foodReminderOn ?? false,
      foodReminderMinute1: s?.foodReminderMinute1 ?? 12 * 60 + 30,
      foodReminderMinute2: s?.foodReminderMinute2 ?? 19 * 60 + 30,
      weightReminderOn: s?.weightReminderOn ?? false,
      weightReminderDay: s?.weightReminderDay ?? DateTime.monday,
      weightReminderMinute: s?.weightReminderMinute ?? 7 * 60,
      eatingWindowOn: s?.eatingWindowOn ?? false,
      eatingWindow:
          EatingWindow(start: s?.eatingWindowStart ?? 12 * 60, length: s?.eatingWindowLength ?? 8 * 60),
      addBurntToLeft: s?.addBurntToLeft ?? true,
      sugarTargetG: s?.sugarTargetG ?? defaultSugarTargetG,
    );
  }

  /// Saves the given options; the others stay.
  Future<void> save(
      {Duration? defaultRest,
      bool? keepScreenOn,
      RestEndAlert? restEndAlert,
      int? weekStartDay,
      bool? foodReminderOn,
      int? foodReminderMinute1,
      int? foodReminderMinute2,
      bool? weightReminderOn,
      int? weightReminderDay,
      int? weightReminderMinute,
      bool? eatingWindowOn,
      EatingWindow? eatingWindow,
      bool? addBurntToLeft,
      int? sugarTargetG}) async {
    await _db.transaction(() async {
      await _db.into(_db.appSettingsRows).insertOnConflictUpdate(AppSettingsRowsCompanion.insert(
          id: const Value(1),
          defaultRestSeconds: Value.absentIfNull(defaultRest?.inSeconds),
          keepScreenOn: Value.absentIfNull(keepScreenOn),
          restEndAlert: Value.absentIfNull(restEndAlert?.index),
          foodReminderOn: Value.absentIfNull(foodReminderOn),
          foodReminderMinute1: Value.absentIfNull(foodReminderMinute1),
          foodReminderMinute2: Value.absentIfNull(foodReminderMinute2),
          weightReminderOn: Value.absentIfNull(weightReminderOn),
          weightReminderDay: Value.absentIfNull(weightReminderDay),
          weightReminderMinute: Value.absentIfNull(weightReminderMinute),
          eatingWindowOn: Value.absentIfNull(eatingWindowOn),
          eatingWindowStart: Value.absentIfNull(eatingWindow?.start),
          eatingWindowLength: Value.absentIfNull(eatingWindow?.length),
          addBurntToLeft: Value.absentIfNull(addBurntToLeft),
          sugarTargetG: Value.absentIfNull(sugarTargetG)));
      if (weekStartDay != null) {
        await _db.into(_db.reviewSettingsRows).insertOnConflictUpdate(
            ReviewSettingsRowsCompanion.insert(id: const Value(1), weekStartDay: Value(weekStartDay)));
      }
    });
    await _changed();
  }
}
