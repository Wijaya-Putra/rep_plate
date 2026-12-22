import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'ai_prompts/coach_prompt.dart';
import 'ai_prompts/meal_prompt.dart';
import 'backup/auto_backup.dart';
import 'backup/backup.dart';
import 'data_deletion/data_deletion.dart';
import 'barcode/barcode.dart';
import 'database.dart';
import 'dates.dart';
import 'food_log/food_log.dart';
import 'food_log/month_stats.dart';
import 'nutrition/nutrition.dart';
import 'nutrition/recipe.dart';
import 'reminders/reminders.dart';
import 'review/adaptive_target.dart';
import 'review/review.dart';
import 'review/weekly_review.dart';
import 'saved_meals/saved_meals.dart';
import 'settings.dart';
import 'targets.dart';
import 'targets/targets.dart';
import 'training/routines.dart';
import 'training/stats.dart';
import 'training/training.dart';
import 'training/rest_timer.dart';
import 'training/workout_log.dart';

export 'ai_prompts/coach_prompt.dart';
export 'ai_prompts/label.dart';
export 'ai_prompts/meal_prompt.dart';
export 'backup/auto_backup.dart';
export 'backup/backup.dart';
export 'data_deletion/data_deletion.dart';
export 'barcode/barcode.dart';
export 'food_log/food_log.dart';
export 'food_log/month_stats.dart' show FoodMonth;
export 'nutrition/label_scan.dart';
export 'nutrition/nutrition.dart';
export 'nutrition/recipe.dart';
export 'reminders/reminders.dart';
export 'review/adaptive_target.dart';
export 'review/review.dart';
export 'review/weekly_review.dart';
export 'saved_meals/saved_meals.dart';
export 'settings.dart';
export 'targets.dart';
export 'targets/targets.dart';
export 'training/routines.dart';
export 'training/stats.dart';
export 'training/training.dart';
export 'training/rest_timer.dart';
export 'training/workout_log.dart';

/// The only thing screens talk to. Owns the database.
class AppLayer extends ChangeNotifier {
  AppLayer(this._db, {this._clock = const SystemClock(), this._off = const NoOffClient(), this._restNotifier = const NoRestNotifier(),
      this._reviewNotifier = const NoReviewNotifier(), this._reminderNotifier = const NoReminderNotifier()});

  final AppDatabase _db;
  final Clock _clock;
  final OffClient _off;
  final RestNotifier _restNotifier;
  final ReviewNotifier _reviewNotifier;
  final ReminderNotifier _reminderNotifier;

  late final settings = Settings(_db, _settingsChanged);
  late final reminders = Reminders(_reminderNotifier, _clock, settings);
  late final review = Review(_db, notifyListeners, _clock);
  late final nutrition = Nutrition(_db, notifyListeners);
  late final barcodes = Barcodes(_db, nutrition, _off);
  late final recipes = Recipes(_db, notifyListeners);
  late final foodLog = FoodLog(_db, notifyListeners, settings);
  late final mealPrompt = MealPrompt(nutrition, foodLog);
  late final savedMeals = SavedMeals(_db, notifyListeners, foodLog);

  late final training = Training(_db, notifyListeners);
  late final targets = Targets(_db, notifyListeners, _profileNow);
  late final backup = Backup(_db, _restored, _clock);
  late final dataDeletion = DataDeletion(_db, notifyListeners, restTimer);
  late final routines = Routines(_db, notifyListeners);
  late final restTimer = RestTimer(_restNotifier, notifyListeners, _clock, settings);
  late final workoutLog = WorkoutLog(_db, notifyListeners, _clock, restTimer);
  late final trainingStats = TrainingStats(workoutLog, currentWeightKg, settings, training.fillMets);
  late final weeklyReview =
      WeeklyReview(_db, _clock, _reviewNotifier, settings, review, foodLog, workoutLog, trainingStats, targets);

  late final autoBackup = AutoBackup(_db, backup, weeklyReview);
  late final coachPrompt = CoachPrompt(profile);
  late final adaptiveTarget = AdaptiveTarget(_clock, review, foodLog, targets, profile);

  /// Fires only when the profile changes (save or backup restore), so tabs can skip other updates.
  final profileChanges = ValueNotifier<int>(0);
  Future<Profile?>? _profile;

  /// Fires only when the settings change (save or backup restore).
  final settingsChanges = ValueNotifier<int>(0);

  Future<void> _settingsChanged() {
    settingsChanges.value++;
    notifyListeners();
    return reminders.schedule();
  }

  Future<void> _restored() async {
    training.libraryReplaced();
    settingsChanges.value++;
    _profileChanged();
    try {
      await reminders.schedule();
    } catch (e) {
      // The import is done, so this must not fail it. The app plans the reminders again at its next start.
      debugPrint('Reminders not scheduled after the import: $e');
    }
  }

  void _profileChanged() {
    _profile = null;
    profileChanges.value++;
    notifyListeners();
  }

  /// Read once and cached until the profile changes.
  Future<Profile?> profile() => _profile ??= _readProfile();

  Future<Profile?> _readProfile() async {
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
      name: row.name,
      photoBase64: row.photoBase64,
      goalWeightKg: row.goalWeightKg,
    );
  }

  /// Stores [p] as it is. Setup uses it; "Profile and Goal" uses [editProfile].
  Future<void> saveProfile(Profile p) async {
    _checkGoalWeight(p, await currentWeightKg() ?? p.weightKg);
    await _writeProfile(p);
    _profileChanged();
  }

  /// Saves an edited profile, where the weight of [p] is the Current Weight as the user left it.
  /// Another weight than the Current Weight becomes a Weight Entry for today, and the profile weight stays,
  /// so the user can undo it in Measures.
  Future<void> editProfile(Profile p) async {
    _checkGoalWeight(p, p.weightKg);
    final current = await currentWeightKg();
    final stored = await profile();
    await _db.transaction(() async {
      await _writeProfile(stored == null ? p : p.withWeight(stored.weightKg));
      if (current != null && p.weightKg != current) {
        await _db.into(_db.weightEntries).insert(
            WeightEntriesCompanion.insert(date: dateOnly(_clock.now()), kg: p.weightKg));
      }
    });
    _profileChanged();
  }

  void _checkGoalWeight(Profile p, double weightKg) {
    final g = p.goalWeightKg;
    if (g == null || p.goal == Goal.maintain) return;
    final error = goalWeightError(p.goal, weightKg, g);
    if (error != null) throw ArgumentError(error);
  }

  Future<void> _writeProfile(Profile p) async {
    await _db.into(_db.profiles).insertOnConflictUpdate(ProfilesCompanion.insert(
      id: const Value(1),
      sex: p.sex,
      ageYears: p.ageYears,
      heightCm: p.heightCm,
      weightKg: p.weightKg,
      activity: p.activity,
      goal: p.goal,
      rateKgPerWeek: p.rateKgPerWeek,
      name: Value(p.name),
      photoBase64: Value(p.photoBase64),
      goalWeightKg: Value(p.goal == Goal.maintain ? null : p.goalWeightKg),
    ));
  }

  /// Newest Weight Entry, else the profile weight.
  Future<double?> currentWeightKg() async {
    final entries = await review.weightEntries();
    return entries.isNotEmpty ? entries.last.kg : (await profile())?.weightKg;
  }

  /// The profile at the Current Weight, for the targets.
  Future<Profile?> _profileNow() async {
    final (p, kg) = await (profile(), currentWeightKg()).wait;
    return p?.withWeight(kg ?? p.weightKg);
  }

  Future<int?> calorieTarget() async => (await targets.today())?.kcal;

  /// Food stats of the month of [month].
  Future<FoodMonth> foodMonth(DateTime month, {required DateTime today}) async {
    final from = DateTime(month.year, month.month);
    final (days, burnt, target) = await (
      foodLog.month(from),
      trainingStats.caloriesBurntByDay(from, DateTime(month.year, month.month + 1)),
      calorieTarget(),
    ).wait;
    return foodMonthOf(
      from,
      {
        for (final d in days)
          dateOnly(d.day): d.totals[Nutrient.energyKcal]!.valueCount == 0 ? null : d.totals[Nutrient.energyKcal]!.sum,
      },
      burnt: burnt,
      target: target,
      settings: await settings.read(),
      today: today,
    );
  }

  /// Sugar of the day, week or month of [anchor] against the Sugar Target. Days after [today] do not count.
  Future<SugarStats> sugarStats(FoodPeriod period, DateTime anchor, {required DateTime today}) async => SugarStats(
        [
          for (final (d, sugar) in await foodLog.sugarByDay(period, anchor)) (d, d.isAfter(today) ? null : sugar),
        ],
        (await settings.read()).sugarTargetG,
      );

  Future<void> close() => _db.close();
}
