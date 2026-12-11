import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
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

  Future<List<Object?>> _load(DateTime now) => Future.wait([
        widget.app.foodLog.dayTotals(now),
        widget.app.targets.today(),
        widget.app.trainingStats.caloriesBurntOn(now),
        widget.app.trainingStats.weeklySeries(_measure, now: now),
        widget.app.trainingStats.recent(),
      ]);

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final theme = ShadTheme.of(context);
    final now = widget.now ?? DateTime.now();
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder<List<Object?>>(
        future: _load(now),
        builder: (context, snapshot) {
          final d = snapshot.data;
          if (d == null) return const Center(child: CircularProgressIndicator());
          final totals = d[0] as Map<Nutrient, NutrientTotal>;
          final t = d[1] as DailyTargets?;
          final burnt = d[2] as double;
          final series = d[3] as List<double>;
          final recent = d[4] as List<RecentWorkout>;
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
              onChanged: (m) => setState(() => _measure = m),
              tabs: [for (final e in _captions.entries) ShadTab(value: e.key, child: Text(e.value.$1))],
            ),
            const SizedBox(height: 8),
            Text(_captions[_measure]!.$2, style: theme.textTheme.muted),
            SizedBox(
              height: 160,
              child: BarChart(BarChartData(
                titlesData: const FlTitlesData(show: false),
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
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${TimeOfDay.fromDateTime(r.workout.startedAt).format(context)}'
                    ' · ${r.workout.startedAt.day}/${r.workout.startedAt.month}'),
                subtitle: Text('${formatAmount(r.summary.volumeKg)} kg'
                    '${r.personalRecords > 0 ? ' · ${r.personalRecords} PR' : ''}'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => WorkoutScreen(app: app, workoutId: r.workout.id))),
              ),
          ]);
        },
      ),
    );
  }
}
