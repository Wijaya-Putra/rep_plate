import 'package:drift/drift.dart';

import '../database.dart';
import '../dates.dart';
import '../food_log/food_log.dart';
import '../nutrition/nutrients.dart';
import '../settings.dart';
import '../targets/targets.dart';
import '../training/stats.dart';
import 'review.dart';

/// Shows the weekly "Weekly Review is ready" notification. The real one uses Android alarms.
abstract interface class ReviewNotifier {
  /// Notifies at [at], then every week at the same weekday and time.
  Future<void> schedule(DateTime at);
}

class NoReviewNotifier implements ReviewNotifier {
  const NoReviewNotifier();
  @override
  Future<void> schedule(DateTime at) async {}
}

/// When the review is ready. Days are DateTime.monday..sunday (1..7).
class ReviewSettings {
  const ReviewSettings({this.reviewDay = DateTime.sunday, this.hour = 19, this.minute = 0});
  final int reviewDay, hour, minute;

  ReviewSettings copyWith({int? reviewDay, int? hour, int? minute}) => ReviewSettings(
      reviewDay: reviewDay ?? this.reviewDay,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute);
}

/// Every number of one Weekly Review. Later tickets (AI coach prompt, adaptive target, backup) read this.
class WeeklyReviewResult {
  const WeeklyReviewResult({
    required this.start,
    required this.workouts,
    required this.volumeKg,
    required this.trainingTime,
    required this.personalRecords,
    required this.loggedDays,
    required this.daysOnTarget,
    required this.averages,
    required this.calorieTarget,
    required this.highAccuracyShare,
    required this.trendStartKg,
    required this.trendEndKg,
    required this.averageFast,
    required this.skipped,
  });

  /// Local midnight of the first day; the week is 7 days.
  final DateTime start;
  final int workouts;
  final double volumeKg;
  final Duration trainingTime;

  /// By the rule of [RecentWorkout.personalRecords].
  final int personalRecords;

  /// Days with at least one Food Log Entry.
  final int loggedDays;

  /// Logged days that are [AppSettings.isOnTarget]; null without a Calorie Target.
  final int? daysOnTarget;

  /// Average daily amount per nutrient. A nutrient is averaged only over days where every entry has a value;
  /// it is absent when no day qualifies.
  final Map<Nutrient, double> averages;
  final int? calorieTarget;

  /// Share (0-1) of the week's kcal from High-accuracy entries; null without kcal.
  final double? highAccuracyShare;

  /// The last weight trend before the week, else the first of two or more in it; null without one.
  final double? trendStartKg;

  /// The last weight trend in the week; null without a Weight Entry in it.
  final double? trendEndKg;

  /// The mean time from the last Food Log Entry of a day to the first of the next day, inside the week.
  /// Null when no two days in a row have entries.
  final Duration? averageFast;

  /// The Skipped Meal Slots of the week, in the user's order.
  final List<SkippedMealSlot> skipped;

  int get skippedCount => skipped.fold(0, (n, s) => n + s.days.length);

  /// Null without both trend values.
  double? get trendChangeKg => trendStartKg == null || trendEndKg == null ? null : trendEndKg! - trendStartKg!;

  double? get avgKcal => averages[Nutrient.energyKcal];
  double? get avgProteinG => averages[Nutrient.proteinG];
}

/// The Weekly Review: settings, notification time and the week's numbers.
class WeeklyReview {
  WeeklyReview(this._db, this._clock, this._notifier, this._settings, this._review, this._foodLog, this._stats, this._targets);

  final AppDatabase _db;
  final Clock _clock;
  final ReviewNotifier _notifier;
  final Settings _settings;
  final Review _review;
  final FoodLog _foodLog;
  final TrainingStats _stats;
  final Targets _targets;

  Future<ReviewSettings> settings() async {
    final r = await _db.select(_db.reviewSettingsRows).getSingleOrNull();
    return r == null
        ? const ReviewSettings()
        : ReviewSettings(reviewDay: r.reviewDay, hour: r.hour, minute: r.minute);
  }

  Future<void> saveSettings(ReviewSettings s) async {
    await _db.into(_db.reviewSettingsRows).insertOnConflictUpdate(ReviewSettingsRowsCompanion.insert(
        id: const Value(1),
        reviewDay: Value(s.reviewDay),
        hour: Value(s.hour),
        minute: Value(s.minute)));
    await scheduleNext();
  }

  /// Asks the notifier for the next review time. Call at app start too.
  Future<void> scheduleNext() async => _notifier.schedule(_latest(await settings()).add(const Duration(days: 7)));

  /// The most recent review moment at or before now.
  Future<DateTime> latestReview() async => _latest(await settings());

  /// Same, for a given settings value.
  DateTime _latest(ReviewSettings s) {
    final now = _clock.now();
    var d = DateTime(now.year, now.month, now.day, s.hour, s.minute);
    d = DateTime(d.year, d.month, d.day - (d.weekday - s.reviewDay + 7) % 7, s.hour, s.minute);
    return d.isAfter(now) ? DateTime(d.year, d.month, d.day - 7, s.hour, s.minute) : d;
  }

  /// The week of the latest review. When the review day is the week start day, the week that just ended.
  Future<WeeklyReviewResult> current() async {
    final weekStartDay = (await _settings.read()).weekStartDay;
    var anchor = await latestReview();
    anchor = DateTime(anchor.year, anchor.month, anchor.day - (anchor.weekday == weekStartDay ? 1 : 0));
    return forWeek(startOfWeek(anchor, weekStartDay));
  }

  /// The review of the 7 days from [start] (local midnight).
  Future<WeeklyReviewResult> forWeek(DateTime start) async {
    final end = DateTime(start.year, start.month, start.day + 7);

    var volume = 0.0;
    var workouts = 0, personalRecords = 0;
    var trainingTime = Duration.zero;
    for (final r in await _stats.recent(limit: null)) {
      if (r.workout.startedAt.isBefore(start) || !r.workout.startedAt.isBefore(end)) continue;
      workouts++;
      volume += r.summary.volumeKg;
      personalRecords += r.personalRecords;
      trainingTime += r.workout.duration!;
    }
    final burnt = await _stats.caloriesBurntByDay(start, end);
    final target = (await _targets.today())?.kcal;
    final settings = await _settings.read();

    final daily = <Nutrient, List<double>>{};
    var loggedDays = 0, daysOnTarget = 0;
    final fasts = <Duration>[];
    DateTime? lastEaten; // on the day before
    var kcal = 0.0, highKcal = 0.0;
    for (var i = 0; i < 7; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      final entries = await _foodLog.entries(day); // by time
      if (lastEaten != null && entries.isNotEmpty) fasts.add(entries.first.at.difference(lastEaten));
      lastEaten = entries.lastOrNull?.at;
      if (entries.isEmpty) continue;
      loggedDays++;
      final eaten = entries.fold(0.0, (s, e) => s + (e.amount(Nutrient.energyKcal) ?? 0));
      if (target != null && settings.isOnTarget(target, burnt: burnt[day] ?? 0, eaten: eaten)) daysOnTarget++;
      for (final n in Nutrient.values) {
        if (entries.every((e) => e.amount(n) != null)) {
          (daily[n] ??= []).add(entries.fold(0.0, (s, e) => s + e.amount(n)!));
        }
      }
      for (final e in entries) {
        final k = e.amount(Nutrient.energyKcal) ?? 0;
        kcal += k;
        if (e.accuracy.level == AccuracyLevel.high) highKcal += k;
      }
    }

    final trend = await _review.weightTrend();
    final inWeek = trend.where((p) => !p.date.isBefore(start) && p.date.isBefore(end)).toList();
    final before = trend.where((p) => p.date.isBefore(start)).toList();
    final baseline = before.isNotEmpty ? before.last : (inWeek.length > 1 ? inWeek.first : null);

    return WeeklyReviewResult(
      start: start,
      workouts: workouts,
      volumeKg: volume,
      trainingTime: trainingTime,
      personalRecords: personalRecords,
      loggedDays: loggedDays,
      daysOnTarget: target == null ? null : daysOnTarget,
      averages: {for (final e in daily.entries) e.key: e.value.reduce((a, b) => a + b) / e.value.length},
      calorieTarget: target,
      highAccuracyShare: kcal == 0 ? null : highKcal / kcal,
      trendStartKg: baseline?.kg,
      trendEndKg: inWeek.lastOrNull?.kg,
      averageFast: fasts.isEmpty ? null : fasts.reduce((a, b) => a + b) ~/ fasts.length,
      skipped: await _foodLog.skippedIn(start, end),
    );
  }
}
