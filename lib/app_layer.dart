import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'database.dart';
import 'targets.dart';
import 'training/training.dart';

export 'targets.dart';
export 'training/training.dart';

/// The only thing screens talk to. Owns the database.
class AppLayer extends ChangeNotifier {
  AppLayer(this._db);

  final AppDatabase _db;

  late final training = Training(_db, notifyListeners);

  Future<Profile?> profile() async {
    final row = await _db.select(_db.profiles).getSingleOrNull();
    if (row == null) return null;
    return Profile(
      sex: row.sex,
      ageYears: row.ageYears,
      heightCm: row.heightCm,
      weightKg: row.weightKg,
      activity: row.activity,
      goal: row.goal,
      rateKgPerWeek: row.rateKgPerWeek,
    );
  }

  Future<void> saveProfile(Profile p) async {
    await _db.into(_db.profiles).insertOnConflictUpdate(ProfilesCompanion.insert(
      id: const Value(1),
      sex: p.sex,
      ageYears: p.ageYears,
      heightCm: p.heightCm,
      weightKg: p.weightKg,
      activity: p.activity,
      goal: p.goal,
      rateKgPerWeek: p.rateKgPerWeek,
    ));
    notifyListeners();
  }

  Future<int?> calorieTarget() async => (await profile())?.calorieTarget;

  Future<void> close() => _db.close();
}
