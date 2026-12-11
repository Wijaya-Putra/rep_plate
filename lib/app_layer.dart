import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'database.dart';
import 'food_log/food_log.dart';
import 'nutrition/nutrition.dart';
import 'review/review.dart';
import 'targets.dart';
import 'training/training.dart';
import 'training/workout_log.dart';

export 'food_log/food_log.dart';
export 'nutrition/nutrition.dart';
export 'review/review.dart';
export 'targets.dart';
export 'training/training.dart';
export 'training/workout_log.dart';

/// The only thing screens talk to. Owns the database.
class AppLayer extends ChangeNotifier {
  AppLayer(this._db, {this._clock = const SystemClock()});

  final AppDatabase _db;
  final Clock _clock;

  late final review = Review(_db, notifyListeners, _clock);
  late final nutrition = Nutrition(_db, notifyListeners);
  late final foodLog = FoodLog(_db, notifyListeners);

  late final training = Training(_db, notifyListeners);
  late final workoutLog = WorkoutLog(_db, notifyListeners, _clock);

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
