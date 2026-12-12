import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../dates.dart';
import '../design.dart';
import 'food_form_screen.dart';
import 'format_home.dart';
import 'profile_shortcuts.dart';
import 'routines_screen.dart';
import 'ui.dart';
import 'workout_screen.dart';

/// Home content: Calories left, macro cards, weekly volume, last Workout. First day shows a "Get started" list.
class HomeBody extends StatefulWidget {
  const HomeBody({super.key, required this.app, this.now});

  final AppLayer app;

  /// Test hook for "today".
  final DateTime? now;

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  late Future<List<Object?>> _data;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    widget.app.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    widget.app.removeListener(_reload);
    super.dispose();
  }

  /// Runs on app changes.
  void _reload() {
    final app = widget.app;
    _now = widget.now ?? DateTime.now();
    _data = Future.wait([
      app.foodLog.dayTotals(_now),
      app.targets.today(),
      app.trainingStats.caloriesBurntOn(_now),
      app.trainingStats.recent(),
      app.trainingStats.weeklySeries(WeekMeasure.volume, now: _now),
      app.workoutLog.activeWorkout(),
      app.foodLog.hasEntries(),
      app.profile(),
    ]);
    if (mounted) setState(() {});
  }

  Future<void> _startWorkout() async {
    final app = widget.app;
    final active = await app.workoutLog.activeWorkout();
    final id = active?.id ?? await app.workoutLog.startWorkout();
    if (mounted) pushScreen<void>(context, WorkoutScreen(app: app, workoutId: id));
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return FutureBuilder<List<Object?>>(
      future: _data,
      builder: (context, snapshot) {
        final d = snapshot.data;
        final calendar = AppIconButton(
          icon: LucideIcons.calendar,
          tooltip: 'Open calendar',
          onPressed: () => pushScreen<void>(context, CalendarPage(app: app)),
        );
        if (d == null) return const AppPage(title: 'Today', body: AppLoading());
        final totals = d[0] as Map<Nutrient, NutrientTotal>;
        final t = d[1] as DailyTargets?;
        final burnt = d[2] as double;
        final recent = d[3] as List<RecentWorkout>;
        final series = d[4] as List<double>;
        final firstDay = !(d[6] as bool) && recent.isEmpty;
        final name = (d[7] as Profile?)?.name;
        final eaten = totals[Nutrient.energyKcal]!.sum;
        final target = t?.kcal ?? 0;
        final left = target - eaten + burnt;
        final used = target + burnt <= 0 ? 0.0 : eaten / (target + burnt);

        Widget stat(String label, Nutrient n, int? goal, Color color) {
          final v = totals[n]!.sum;
          return Expanded(
            child: AppStatCard(
              label: label,
              value: formatAmount(v),
              unit: 'g',
              caption: 'of ${goal ?? '-'} g',
              fraction: goal == null || goal == 0 ? 0 : v / goal,
              color: color,
            ),
          );
        }

        final hero = AppHeroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: double.infinity, child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
              const Text('CALORIES LEFT',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.78)),
              Text(firstDay ? 'Nothing logged yet' : '${(used * 100).round()}% used',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ])),
            const SizedBox(height: 2),
            bigNumber(thousands(firstDay ? target : left), ' kcal',
                size: 64, unitSize: 22, color: const Color(0xFFFFFFFF)),
            const SizedBox(height: 12),
            AppProgressBar(firstDay ? 0 : used,
                color: const Color(0xFFFFFFFF), track: AppColors.primaryBarTrack, height: 8),
            const SizedBox(height: 12),
            if (firstDay)
              const Text('Your Calorie Target for today. Log a meal to start counting down.',
                  style: TextStyle(fontSize: 14))
            else
              Row(children: [
                for (final (label, value) in [
                  ('Calorie Target', thousands(target)),
                  ('Eaten', thousands(eaten)),
                  ('Burnt', '+${thousands(burnt)}'),
                ])
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      bigNumber(value, '', size: 24, unitSize: 24, color: const Color(0xFFFFFFFF)),
                    ]),
                  ),
              ]),
          ]),
        );

        final children = <Widget>[
          hero,
          if (firstDay) ...[
            const AppSectionLabel('Get started'),
            AppGroup(children: [
              AppTile(
                icon: LucideIcons.utensils,
                title: 'Log your first meal',
                subtitle: 'Search, scan a label or snap a photo',
                onTap: () => pushScreen<void>(context, FoodPickerScreen(app: app)),
              ),
              AppTile(
                icon: LucideIcons.dumbbell,
                title: 'Create a Routine',
                subtitle: 'Save the exercises you repeat',
                onTap: () => createRoutine(context, app),
              ),
              AppTile(
                icon: LucideIcons.scale,
                title: 'Log your weight',
                subtitle: 'Track progress toward your Goal',
                onTap: () => pushScreen<void>(context, MeasuresPage(app: app)),
              ),
            ]),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Icon(LucideIcons.chartColumn, size: 22, color: AppColors.inkFaint),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Your volume chart and recent workouts show up here after your first workout.',
                      style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14)),
                ),
              ]),
            ),
          ] else ...[
            Row(children: [
              stat('Protein', Nutrient.proteinG, t?.proteinG, AppColors.primary),
              const SizedBox(width: 8),
              stat('Carbs', Nutrient.carbohydrateG, t?.carbsG, AppColors.sky),
              const SizedBox(width: 8),
              stat('Fat', Nutrient.fatG, t?.fatG, AppColors.warning),
            ]),
            Row(children: [
              Expanded(
                child: AppButton('Log food',
                    icon: LucideIcons.plus, onPressed: () => pushScreen<void>(context, FoodPickerScreen(app: app))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(d[5] == null ? 'Start workout' : 'Resume workout',
                    kind: AppButtonKind.dark, icon: LucideIcons.dumbbell, onPressed: _startWorkout),
              ),
            ]),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  const Text('Volume this week', style: AppText.cardTitle),
                  bigNumber(thousands(series.last), ' kg', size: 26, unitSize: 15, unitColor: AppColors.inkMuted),
                ]),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  const SizedBox(height: 72, child: Center(child: Text('No workouts yet. Finish one to see the chart.')))
                else
                  _WeekBars(series: series, now: _now),
              ]),
            ),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  height: 44,
                  child: Row(children: [
                    const SizedBox(width: 16),
                    const Expanded(child: Text('Last workout', style: AppText.cardTitle)),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => pushScreen<void>(context, StatisticsPage(app: app)),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text('See all',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                    ),
                  ]),
                ),
                if (recent.isEmpty)
                  const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 14), child: Text('No workouts yet'))
                else
                  _LastWorkout(app: app, r: recent.first),
              ]),
            ),
          ],
        ];
        return AppPage(
          subtitle: dayLabel(_now),
          titleWidget: Text(!firstDay ? 'Today' : name == null ? 'Welcome' : 'Welcome, $name',
              style: AppText.homeTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          actions: [if (!firstDay) calendar],
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
            children: [for (final (i, c) in children.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 10), child: c)],
          ),
        );
      },
    );
  }
}

class _LastWorkout extends StatelessWidget {
  const _LastWorkout({required this.app, required this.r});

  final AppLayer app;
  final RecentWorkout r;

  @override
  Widget build(BuildContext context) {
    final w = r.workout;
    final minutes = w.duration?.inMinutes;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => pushScreen<void>(context, WorkoutScreen(app: app, workoutId: w.id)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.page))),
          child: Row(children: [
            const AppIconChip(LucideIcons.dumbbell, dark: true, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(w.name, style: AppText.cardTitle),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    [
                      dayLabel(w.startedAt),
                      if (minutes != null) '$minutes min',
                      '${thousands(r.summary.volumeKg)} kg',
                      if (r.personalRecords > 0) '${r.personalRecords} PR${r.personalRecords > 1 ? 's' : ''}',
                    ].join(' · '),
                    style: AppText.bodySmall,
                  ),
                ),
              ]),
            ),
            const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.inkFaint),
          ]),
        ),
      ),
    );
  }
}

/// Eight weekly bars, oldest first. The current week is solid blue.
class _WeekBars extends StatelessWidget {
  const _WeekBars({required this.series, required this.now});

  final List<double> series;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final top = series.reduce(max);
    return Row(children: [
      for (final (i, v) in series.indexed)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(children: [
              SizedBox(
                height: 56,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    widthFactor: 0.62,
                    child: Container(
                      height: top == 0 ? 2 : max(2.0, v / top * 56),
                      decoration: BoxDecoration(
                        color: i == series.length - 1 ? AppColors.primary : AppColors.primaryBarSoft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Builder(builder: (_) {
                // Week i is (series.length - 1 - i) weeks before this week.
                final s = startOfWeek(DateTime(now.year, now.month, now.day - 7 * (series.length - 1 - i)), weekStartDay(context));
                final last = i == series.length - 1;
                return Text('${s.day}/${s.month}',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: last ? FontWeight.w700 : FontWeight.w400,
                        color: last ? AppColors.ink : AppColors.inkMuted));
              }),
            ]),
          ),
        ),
    ]);
  }
}
