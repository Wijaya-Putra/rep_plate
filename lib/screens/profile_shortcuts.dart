import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../dates.dart';
import '../design.dart';
import '../format.dart';
import 'exercises_screen.dart';
import 'food_screen.dart';
import 'history_screens.dart';
import 'ui.dart';
import 'weight_screen.dart';

/// The Exercise library (search, filters, custom Exercises).
class ExercisesShortcutPage extends StatelessWidget {
  const ExercisesShortcutPage({super.key, required this.app});
  final AppLayer app;

  @override
  Widget build(BuildContext context) => ExercisesScreen(app: app);
}

/// Weight Entries with a trend chart and a button to add one.
class MeasuresPage extends StatelessWidget {
  const MeasuresPage({super.key, required this.app});
  final AppLayer app;

  @override
  Widget build(BuildContext context) => WeightScreen(app: app);
}

class _Stats {
  _Stats(this.workouts, this.records);
  final List<(Workout, WorkoutSummary)> workouts; // oldest first, last 12
  final List<_Pr> records;
}

/// The best result of one Exercise and the day it was set.
class _Pr {
  _Pr(this.name, this.text, this.date);
  final String name, text;
  final DateTime? date;
}

const _measureUnits = {WeekMeasure.duration: 'min', WeekMeasure.volume: 'kg', WeekMeasure.reps: 'reps'};

/// Duration, Volume or Reps per Workout and Personal Records per Exercise. Warm-up Sets are left out by [TrainingStats].
class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key, required this.app});
  final AppLayer app;

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  WeekMeasure _measure = WeekMeasure.volume;

  AppLayer get app => widget.app;

  Future<_Stats> _load() async {
    final past = await app.workoutLog.pastWorkouts();
    final rows = <(Workout, WorkoutSummary)>[];
    final exercises = <int, Exercise>{};
    for (final w in past.reversed) {
      rows.add((w, await app.trainingStats.summary(w.id)));
      for (final e in w.exercises) {
        exercises[e.exercise.id] = e.exercise;
      }
    }
    final prs = <_Pr>[];
    for (final e in exercises.values) {
      final r = await app.trainingStats.records(e.id);
      final best = r.bestWeightKg;
      final bestSet = r.bestSet;
      if (best == null && bestSet == null) continue; // no record yet
      final reps = r.mostRepsAtWeight[best];
      final history = await app.trainingStats.history(e.id); // newest first
      final session = history.where((h) => h.sets.any((s) => best != null
          ? s.weightKg == best
          : e.type.hasReps
              ? s.reps == bestSet!.reps
              : s.id == bestSet!.id));
      prs.add(_Pr(e.name, best != null ? '${formatKg(best)}${reps == null ? '' : ' × $reps'}' : setText(bestSet!),
          session.isEmpty ? null : session.first.startedAt));
    }
    prs.sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0))); // newest first
    return _Stats(rows.length > 12 ? rows.sublist(rows.length - 12) : rows, prs);
  }

  double _value((Workout, WorkoutSummary) r) => switch (_measure) {
        WeekMeasure.duration => (r.$1.duration?.inSeconds ?? 0) / 60,
        WeekMeasure.volume => r.$2.volumeKg,
        WeekMeasure.reps => r.$2.totalReps.toDouble(),
      };

  @override
  Widget build(BuildContext context) {
    final label = {WeekMeasure.duration: 'Duration', WeekMeasure.volume: 'Volume', WeekMeasure.reps: 'Reps'};
    return AppPage(
      title: 'Statistics',
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder<_Stats>(
          future: _load(),
          builder: (context, snapshot) {
            final s = snapshot.data;
            if (s == null) return const AppLoading();
            if (s.workouts.isEmpty) return const Center(child: Text('No finished workouts yet'));
            final values = [for (final r in s.workouts) _value(r)];
            final top = values.reduce(max);
            final unit = _measureUnits[_measure]!;
            final latest = s.workouts.last.$1;
            final months = <String>[];
            for (final r in s.workouts) {
              final m = monthAbbr(r.$1.startedAt);
              if (months.isEmpty || months.last != m) months.add(m);
            }
            return ListView(padding: const EdgeInsets.all(16), children: [
              AppSegmented<WeekMeasure>(
                semanticLabel: 'Show',
                value: _measure,
                options: [for (final e in label.entries) (e.key, e.value)],
                onChanged: (m) => setState(() => _measure = m),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: double.infinity, child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
                    Text('${label[_measure]} per workout', style: AppText.cardTitle),
                    Text(_measure == WeekMeasure.duration ? 'minutes' : unit, style: AppText.caption),
                  ])),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                        'Last ${s.workouts.length == 1 ? 'workout' : countOf(s.workouts.length, 'workout', 'workouts')} · '
                        '${_measure == WeekMeasure.duration ? 'average ${(values.reduce((a, b) => a + b) / values.length).round()} min' : 'warm-up sets left out'}',
                        style: AppText.bodySmall),
                  ),
                  const SizedBox(height: 12),
                  Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 6, children: [
                    bigNumber(thousands(values.last), ' $unit', size: 32, unitSize: 32),
                    Text('${latest.name} · ${dayLabel(latest.startedAt)}', style: AppText.bodySmall),
                  ]),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 22),
                    child: SizedBox(
                      height: 120,
                      child: Stack(clipBehavior: Clip.none, children: [
                        // Y-axis ticks: dashed rules at round values below the tallest bar.
                        for (final t in _ticks(top))
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: t / top * 120,
                            child: Stack(clipBehavior: Clip.none, children: [
                              const DashedLine(color: AppColors.border),
                              Positioned(
                                right: -22,
                                top: -16,
                                child: Text('${_tick(t)}${_measure == WeekMeasure.duration ? 'm' : ''}', style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                              ),
                            ]),
                          ),
                        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      for (final (i, v) in values.indexed)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            // Few Workouts have wide columns; their bars stay narrow.
                            child: Center(
                              heightFactor: 1,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 40),
                                child: FractionallySizedBox(
                                  widthFactor: 0.7,
                                  child: Container(
                                    height: top == 0 ? 2 : max(2.0, v / top * 120),
                                    decoration: BoxDecoration(
                                      color: i == values.length - 1 ? AppColors.primary : AppColors.primaryBarSoft,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    for (final m in months) Text(m, style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                  ]),
                ]),
              ),
              const SizedBox(height: 4),
              const AppSectionLabel('Personal Records'),
              if (s.records.isEmpty)
                const AppCard(child: Text('No records yet', style: AppText.bodySmall))
              else AppGroup(children: [
                for (final r in s.records)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Row(children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(color: AppColors.warningTint, borderRadius: BorderRadius.circular(AppRadius.chip)),
                          child: const Icon(LucideIcons.trophy, size: 18, color: AppColors.warningDeep),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(r.name, style: AppText.body),
                            if (r.date != null)
                              Padding(padding: const EdgeInsets.only(top: 2), child: Text(dayLabel(r.date!), style: AppText.bodySmall)),
                          ]),
                        ),
                        Text(r.text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
              ]),
            ]);
          },
        ),
      ),
    );
  }
}

/// Round tick values (1, 2 or 5 times a power of 10) below [top]; about two of them.
List<double> _ticks(double top) {
  if (top <= 0) return const [];
  final raw = top / 2.5;
  final pow10 = pow(10, (log(raw) / ln10).floor()).toDouble();
  final step = [1, 2, 5, 10].map((m) => m * pow10).firstWhere((s) => s >= raw);
  return [for (var t = step; t < top; t += step) t];
}

String _tick(double t) => t >= 1000 ? '${formatAmount(t / 1000)}k' : formatAmount(t);

class _DayData {
  _DayData(this.workoutDays);
  final Set<DateTime> workoutDays;
}

/// A month grid. Days with a Workout have a dot (food-only days have none, as in the mockup). Tap a day to see it; today is selected first.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key, required this.app, this.initialMonth, this.now});
  final AppLayer app;
  final DateTime? initialMonth;

  /// Test hook for "today".
  final DateTime? now;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late final _today = dateOnly(widget.now ?? DateTime.now());
  late DateTime _month = DateTime((widget.initialMonth ?? _today).year, (widget.initialMonth ?? _today).month);
  late DateTime _selected = _today;

  Future<_DayData> _load() async =>
      _DayData({for (final w in await widget.app.workoutLog.pastWorkouts()) dateOnly(w.startedAt)});

  /// The Workouts and food of [day]. A day without a Workout, up to today, is a rest day.
  Future<Widget> _dayCard(DateTime day) async {
    final app = widget.app;
    final food = await app.foodLog.entries(day);
    final totals = food.isEmpty ? null : await app.foodLog.dayTotals(day);
    // As in the Food Diary: N/A when no entry has a value, else the total and how many N/A it leaves out.
    String total(Nutrient n, String Function(double sum) text) {
      final t = totals![n]!;
      return t.isNA ? 'N/A' : '${text(t.sum)}${t.leftOut == 0 ? '' : ' (${t.leftOut} N/A)'}';
    }

    String g(Nutrient n) => total(n, formatAmount);
    final kcal = totals == null ? null : total(Nutrient.energyKcal, (v) => '${thousands(v)} kcal');
    final workouts = [
      for (final w in await app.workoutLog.pastWorkouts())
        if (dateOnly(w.startedAt) == day)
          AppTile(
            icon: LucideIcons.dumbbell,
            title: w.name,
            subtitle: [
              if (w.duration != null) '${w.duration!.inMinutes} min',
              countOf(w.exercises.length, 'exercise', 'exercises'),
              '${thousands((await app.trainingStats.summary(w.id)).volumeKg)} kg',
            ].join(' · '),
            onTap: () => pushScreen<void>(context, WorkoutDetailScreen(app: app, workoutId: w.id)),
          ),
    ];
    void seeFood() => pushScreen<void>(context, AppPage(title: 'Food', body: FoodDaily(app: app, day: day)));
    if (workouts.isEmpty && !day.isAfter(_today)) {
      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
          Text('Rest day. ${kcal == null ? 'No food' : 'Food: $kcal'} logged, no workout.',
              style: AppText.body.copyWith(color: AppColors.inkMuted)),
          Row(spacing: 10, children: [
            Expanded(child: AppButton('See food', kind: AppButtonKind.tint, small: true, onPressed: seeFood)),
            Expanded(
              child: AppButton('Log a workout', kind: AppButtonKind.outline, small: true, onPressed: () => _logWorkout(day)),
            ),
          ]),
        ]),
      );
    }
    final rows = [
      ...workouts,
      if (totals != null)
        AppTile(
          icon: LucideIcons.utensils,
          title: 'Food',
          subtitle: '$kcal · P ${g(Nutrient.proteinG)} · C ${g(Nutrient.carbohydrateG)} · F ${g(Nutrient.fatG)}',
          onTap: seeFood,
        ),
    ];
    return rows.isEmpty ? const AppCard(child: Text('Nothing logged')) : AppGroup(children: rows);
  }

  Future<void> _logWorkout(DateTime day) async {
    final app = widget.app;
    final id = await app.workoutLog.logPastWorkout(day);
    if (!mounted) return;
    final saved = await pushScreen<bool>(context, EditWorkoutScreen(app: app, workoutId: id));
    // Closed without Save: no empty Workout stays behind.
    if (saved == null) await app.workoutLog.deleteWorkout(id);
  }

  @override
  Widget build(BuildContext context) {
    final start = weekStartDay(context);
    final lead = (DateTime(_month.year, _month.month).weekday - start + 7) % 7;
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    return AppPage(
      title: 'Calendar',
      body: ListenableBuilder(
        listenable: widget.app,
        builder: (context, _) => FutureBuilder<_DayData>(
          future: _load(),
          builder: (context, snapshot) {
            final data = snapshot.data;
            return ListView(padding: const EdgeInsets.all(16), children: [
              AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Transform.translate(
                    offset: const Offset(0, -6),
                    child: Row(children: [
                      AppIconButton(
                        icon: LucideIcons.chevronLeft,
                        tooltip: 'Previous month',
                        onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                      ),
                      Expanded(
                        child: Text('${monthNames[_month.month - 1]} ${_month.year}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      AppIconButton(
                        icon: LucideIcons.chevronRight,
                        tooltip: 'Next month',
                        onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                      ),
                    ]),
                  ),
                  Row(children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(weekdayAbbrs[(start - 1 + i) % 7], textAlign: TextAlign.center, style: AppText.label.copyWith(fontSize: 12)),
                        ),
                      ),
                  ]),
                  for (var row = 0; row < (lead + count + 6) ~/ 7; row++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Row(children: [
                        for (var col = 0; col < 7; col++)
                          Expanded(
                            child: () {
                              final n = row * 7 + col - lead + 1;
                              if (n < 1 || n > count) return const SizedBox(height: 44);
                              return _cell(data, DateTime(_month.year, _month.month, n));
                            }(),
                          ),
                      ]),
                    ),
                  const SizedBox(height: 8),
                  Row(children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    const Text('Workout', style: AppText.caption),
                    const SizedBox(width: 16),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primary, width: 2)),
                    ),
                    const SizedBox(width: 6),
                    const Text('Today', style: AppText.caption),
                  ]),
                ]),
              ),
              const SizedBox(height: 4),
              AppSectionLabel(dayLabel(_selected)),
              FutureBuilder<Widget>(
                future: _dayCard(_selected),
                builder: (context, snapshot) => snapshot.data ?? const SizedBox.shrink(),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _cell(_DayData? data, DateTime day) {
    final marked = data?.workoutDays.contains(day) ?? false;
    final selected = day == _selected, today = day == _today;
    final fg = selected
        ? AppColors.white
        : today
            ? AppColors.primaryDark
            : day.isAfter(_today)
                ? AppColors.placeholder
                : AppColors.ink;
    return GestureDetector(
      key: ValueKey('day-${isoDate(day)}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = day),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : null,
          border: today && !selected ? Border.all(color: AppColors.primary, width: 2) : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          Text('${day.day}',
              style: TextStyle(
                  fontSize: 15, fontWeight: selected || today ? FontWeight.w700 : FontWeight.w500, color: fg)),
          if (marked)
            Positioned(
              bottom: -8,
              child: Container(
                key: ValueKey('mark-${isoDate(day)}'),
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: selected ? AppColors.white : AppColors.primary, shape: BoxShape.circle),
              ),
            ),
        ]),
      ),
    );
  }
}
