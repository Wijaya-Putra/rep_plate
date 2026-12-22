import 'package:drift/drift.dart';

import '../database.dart';
import '../targets.dart';

/// A target the user can set by hand.
enum Target { kcal, proteinG, fatG, carbsG }

/// The day's Calorie Target and macro targets.
class DailyTargets {
  const DailyTargets(this.kcal, this.proteinG, this.fatG, this.carbsG, this.overridden);
  final int kcal;
  final int proteinG;
  final int fatG;
  final int carbsG;

  /// The targets the user set by hand; the others are defaults.
  final Set<Target> overridden;
}

/// The targets for [p]: the values set by hand in [o], else protein 2.0 g per kg, fat 25 % of kcal, carbohydrates the rest.
DailyTargets targetsFor(Profile p, [TargetOverrideRow? o]) {
  final kcal = o?.kcal ?? p.calorieTarget;
  final protein = o?.proteinG ?? 2.0 * p.weightKg;
  final fat = o?.fatG ?? kcal * 0.25 / 9;
  final carbs = o?.carbsG ?? (kcal - protein * 4 - fat * 9).clamp(0, double.infinity) / 4;
  return DailyTargets(kcal, protein.round(), fat.round(), carbs.round(), {
    if (o?.kcal != null) Target.kcal,
    if (o?.proteinG != null) Target.proteinG,
    if (o?.fatG != null) Target.fatG,
    if (o?.carbsG != null) Target.carbsG,
  });
}

/// Calorie Target and macro targets: defaults from the profile at the Current Weight, or the user's overrides.
class Targets {
  Targets(this._db, this._changed, this._profile);

  final AppDatabase _db;
  final void Function() _changed;

  /// The profile at the Current Weight.
  final Future<Profile?> Function() _profile;

  Future<DailyTargets?> today() async {
    final (o, p) = await (_db.select(_db.targetOverrides).getSingleOrNull(), _profile()).wait;
    return p == null ? null : targetsFor(p, o);
  }

  /// The defaults from the profile and Goal, ignoring every override.
  Future<DailyTargets?> suggested() async {
    final p = await _profile();
    return p == null ? null : targetsFor(p);
  }

  /// Sets [target] by hand. A null [value] resets it to the default.
  Future<void> override(Target target, int? value) async {
    final v = Value(value);
    await _db.into(_db.targetOverrides).insertOnConflictUpdate(switch (target) {
      Target.kcal => TargetOverridesCompanion(id: const Value(1), kcal: v),
      Target.proteinG => TargetOverridesCompanion(id: const Value(1), proteinG: v),
      Target.fatG => TargetOverridesCompanion(id: const Value(1), fatG: v),
      Target.carbsG => TargetOverridesCompanion(id: const Value(1), carbsG: v),
    });
    _changed();
  }
}
