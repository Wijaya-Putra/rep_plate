import 'package:drift/drift.dart';

import 'database.dart';

/// The app options. [defaultRest] zero means no rest timer. [weekStartDay] is DateTime.monday..sunday (1..7).
class AppSettings {
  const AppSettings(
      {required this.defaultRest,
      required this.keepScreenOn,
      required this.vibrateOnRestEnd,
      required this.weekStartDay});

  final Duration defaultRest;
  final bool keepScreenOn, vibrateOnRestEnd;
  final int weekStartDay;
}

/// Reads and saves the app options. Nothing saved means the default of each column.
class Settings {
  Settings(this._db, this._changed);

  final AppDatabase _db;
  final void Function() _changed;

  Future<AppSettings> read() async {
    final s = await _db.select(_db.appSettingsRows).getSingleOrNull();
    final week = await _db.select(_db.reviewSettingsRows).getSingleOrNull();
    return AppSettings(
      defaultRest: Duration(seconds: s?.defaultRestSeconds ?? 90),
      keepScreenOn: s?.keepScreenOn ?? true,
      vibrateOnRestEnd: s?.vibrateOnRestEnd ?? true,
      weekStartDay: week?.weekStartDay ?? DateTime.monday,
    );
  }

  /// Saves the given options; the others stay.
  Future<void> save({Duration? defaultRest, bool? keepScreenOn, bool? vibrateOnRestEnd, int? weekStartDay}) async {
    await _db.transaction(() async {
      await _db.into(_db.appSettingsRows).insertOnConflictUpdate(AppSettingsRowsCompanion.insert(
          id: const Value(1),
          defaultRestSeconds: Value.absentIfNull(defaultRest?.inSeconds),
          keepScreenOn: Value.absentIfNull(keepScreenOn),
          vibrateOnRestEnd: Value.absentIfNull(vibrateOnRestEnd)));
      if (weekStartDay != null) {
        await _db.into(_db.reviewSettingsRows).insertOnConflictUpdate(
            ReviewSettingsRowsCompanion.insert(id: const Value(1), weekStartDay: Value(weekStartDay)));
      }
    });
    _changed();
  }
}
