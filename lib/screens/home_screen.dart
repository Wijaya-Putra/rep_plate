import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'ui.dart';
import 'workout_screen.dart';

const _captions = {
  WeekMeasure.duration: ('Duration', 'Duration per week (min)'),
  WeekMeasure.volume: ('Volume', 'Volume per week (kg)'),
  WeekMeasure.reps: ('Reps', 'Reps per week'),
};

/// Home content: today's food and Calories Burnt, macro bars, weekly chart, recent Workouts.
class HomeBody extends StatefulWidget {
  const HomeBody({super.key, required this.app, this.now});

  final AppLayer app;

  /// Test hook for "today".
  final DateTime? now;

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  WeekMeasure _measure = WeekMeasure.duration;

  late Future<List<Object?>> _base;
  late Future<List<double>> _series;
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

  /// Runs on app changes. The chart toggle reloads only the series.
  void _reload() {
    final app = widget.app;
    _now = widget.now ?? DateTime.now();
    _base = Future.wait([
      app.foodLog.dayTotals(_now),
      app.targets.today(),
      app.trainingStats.caloriesBurntOn(_now),
      app.trainingStats.recent(),
    ]);
    _loadSeries();
    if (mounted) setState(() {});
  }

  void _loadSeries() {
    _series = widget.app.trainingStats.weeklySeries(_measure, now: _now);
    _data = Future.wait([_base, _series]).then((r) => [...r[0], r[1]]);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final theme = ShadTheme.of(context);
    return FutureBuilder<List<Object?>>(
        future: _data,
        builder: (context, snapshot) {
          final d = snapshot.data;
          if (d == null) return const AppLoading();
          final totals = d[0] as Map<Nutrient, NutrientTotal>;
          final t = d[1] as DailyTargets?;
          final burnt = d[2] as double;
          final recent = d[3] as List<RecentWorkout>;
          final series = d[4] as List<double>;
          final eaten = totals[Nutrient.energyKcal]!.sum;
          Widget bar(String label, Nutrient n, int? target) {
            final v = totals[n]!.sum;
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$label ${formatAmount(v)} / ${target ?? '-'} g', style: theme.textTheme.small),
                const SizedBox(height: 4),
                ShadProgress(value: target == null || target == 0 ? 0 : (v / target).clamp(0, 1).toDouble()),
              ]),
            );
          }

          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 88), children: [
            ShadCard(
              title: Text('${formatAmount(eaten)} kcal eaten'),
              description: Text('of ${t?.kcal ?? '-'} kcal · ${formatAmount(burnt)} kcal burnt'),
              child: Column(children: [
                ShadProgress(value: t == null || t.kcal == 0 ? 0 : (eaten / t.kcal).clamp(0, 1).toDouble()),
                bar('Protein', Nutrient.proteinG, t?.proteinG),
                bar('Carbs', Nutrient.carbohydrateG, t?.carbsG),
                bar('Fat', Nutrient.fatG, t?.fatG),
              ]),
            ),
            const SizedBox(height: 16),
            ShadTabs<WeekMeasure>(
              value: _measure,
              onChanged: (m) => setState(() {
                _measure = m;
                _loadSeries();
              }),
              tabs: [for (final e in _captions.entries) ShadTab(value: e.key, child: Text(e.value.$1))],
            ),
            const SizedBox(height: 8),
            Text(_captions[_measure]!.$2, style: theme.textTheme.muted),
            if (recent.isEmpty)
              const SizedBox(height: 160, child: Center(child: Text('No workouts yet. Finish one to see the chart.')))
            else
              SizedBox(
              height: 160,
              child: BarChart(BarChartData(
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (i, _) {
                        // Week i starts on the Monday (series.length - 1 - i) weeks before this week's Monday.
                        final start = DateTime(_now.year, _now.month, _now.day - (_now.weekday - 1) - 7 * (series.length - 1 - i.toInt()));
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${start.day}/${start.month}', style: const TextStyle(fontSize: 10)),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (final (i, v) in series.indexed)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(toY: v, color: theme.colorScheme.primary, width: 14),
                    ]),
                ],
              )),
            ),
            const SizedBox(height: 16),
            Text('Recent Workouts', style: theme.textTheme.large),
            if (recent.isEmpty) const Padding(padding: EdgeInsets.only(top: 8), child: Text('No workouts yet')),
            for (final r in recent)
              AppTile(
                title: '${formatTime(r.workout.startedAt)}'
                    ' · ${r.workout.startedAt.day}/${r.workout.startedAt.month}',
                subtitle: '${formatAmount(r.summary.volumeKg)} kg'
                    '${r.personalRecords > 0 ? ' · ${r.personalRecords} PR' : ''}',
                onTap: () => pushScreen<void>(context, WorkoutScreen(app: app, workoutId: r.workout.id)),
              ),
          ]);
        },
    );
  }
}
