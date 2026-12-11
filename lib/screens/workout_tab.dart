import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'routines_screen.dart';
import 'workout_screen.dart';

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Resumes the Workout in progress, or starts one (from a Routine if [routineId] is set), then opens it.
Future<void> _start(
  BuildContext context,
  AppLayer app, {
  int? routineId,
}) async {
  final active = await app.workoutLog.activeWorkout();
  final id =
      active?.id ?? await app.workoutLog.startWorkout(routineId: routineId);
  if (context.mounted) _push(context, WorkoutScreen(app: app, workoutId: id));
}

Future<String?> _askName(BuildContext context) {
  final c = TextEditingController();
  return showShadDialog<String>(
    context: context,
    builder: (context) => ShadDialog(
      title: const Text('New Routine'),
      actions: [
        ShadButton.outline(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ShadButton(
          onPressed: () => Navigator.pop(
            context,
            c.text.trim().isEmpty ? null : c.text.trim(),
          ),
          child: const Text('Save'),
        ),
      ],
      child: ShadInput(
        controller: c,
        autofocus: true,
        placeholder: const Text('Name'),
      ),
    ),
  );
}

/// Start a Workout, or open a Routine.
class WorkoutTab extends StatelessWidget {
  const WorkoutTab({super.key, required this.app});

  final AppLayer app;

  Future<void> _create(BuildContext context) async {
    final name = await _askName(context);
    if (name == null) return;
    final id = await app.routines.create(name);
    if (context.mounted) {
      _push(context, RoutineDetailScreen(app: app, routineId: id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder<List<Routine>>(
        future: app.routines.all(),
        builder: (context, snapshot) {
          final routines = snapshot.data;
          return Scaffold(
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Workout', style: theme.textTheme.h3),
                  const SizedBox(height: 16),
                  ShadButton(
                    onPressed: () => _start(context, app),
                    leading: const Icon(LucideIcons.play),
                    child: const Text('Start Empty Workout'),
                  ),
                  const SizedBox(height: 8),
                  ShadButton.outline(
                    onPressed: () => _create(context),
                    leading: const Icon(LucideIcons.plus),
                    child: const Text('New Routine'),
                  ),
                  const SizedBox(height: 16),
                  if (routines == null)
                    const Center(child: CircularProgressIndicator())
                  else if (routines.isEmpty)
                    Center(
                      child: Text(
                        'No Routines yet',
                        style: theme.textTheme.muted,
                      ),
                    )
                  else
                    for (final r in routines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => _push(
                            context,
                            RoutineDetailScreen(app: app, routineId: r.id),
                          ),
                          child: ShadCard(
                            title: Text(r.name),
                            description: Text(
                              r.exercises
                                  .take(3)
                                  .map(
                                    (e) =>
                                        '${e.sets.length} x ${e.exercise.name}',
                                  )
                                  .join(' · '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            footer: Row(
                              children: [
                                ShadButton.secondary(
                                  onPressed: () =>
                                      _start(context, app, routineId: r.id),
                                  child: const Text('Start Routine'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

enum RoutineMetric {
  volume('Volume', 'kg'),
  reps('Reps', 'reps'),
  duration('Duration', 'min');

  const RoutineMetric(this.label, this.unit);
  final String label;
  final String unit;

  /// Planned total of the Exercise's working Sets (warm-ups left out).
  double of(RoutineExerciseItem e) {
    final sets = e.sets.where((s) => s.type != SetType.warmUp);
    return switch (this) {
      volume => sets.fold(0.0, (t, s) => t + (s.weightKg ?? 0) * (s.reps ?? 0)),
      reps => sets.fold(0.0, (t, s) => t + (s.reps ?? 0)),
      duration => sets.fold(0.0, (t, s) => t + (s.durationSeconds ?? 0) / 60),
    };
  }
}

/// One Routine: planned Volume, Reps or Duration for each Exercise, with Start and Edit.
// shortcut: the chart shows the plan; Workouts do not link back to a Routine, so there is no history. Upgrade with a routineId column.
class RoutineDetailScreen extends StatelessWidget {
  const RoutineDetailScreen({
    super.key,
    required this.app,
    required this.routineId,
  });

  final AppLayer app;
  final int routineId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) => FutureBuilder<Routine>(
      future: app.routines.routine(routineId),
      builder: (context, snapshot) {
        final r = snapshot.data;
        if (r == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text(r.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ShadTabs<RoutineMetric>(
                value: RoutineMetric.volume,
                tabs: [
                  for (final m in RoutineMetric.values)
                    ShadTab(
                      value: m,
                      content: _Chart(r, m),
                      child: Text(m.label),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              ShadButton(
                onPressed: () => _start(context, app, routineId: r.id),
                child: const Text('Start Routine'),
              ),
              const SizedBox(height: 8),
              ShadButton.outline(
                onPressed: () =>
                    _push(context, RoutineScreen(app: app, routineId: r.id)),
                child: const Text('Edit Routine'),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _Chart extends StatelessWidget {
  const _Chart(this.routine, this.metric);

  final Routine routine;
  final RoutineMetric metric;

  @override
  Widget build(BuildContext context) {
    final values = [for (final e in routine.exercises) metric.of(e)];
    final color = ShadTheme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Planned ${metric.label.toLowerCase()} (${metric.unit})',
            style: ShadTheme.of(context).textTheme.muted,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                maxY: max(1, values.fold(0.0, max)) * 1.1,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (i, _) => Text(
                        '${i.toInt() + 1}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  for (final (i, v) in values.indexed)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(toY: v, color: color, width: 16),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final (i, e) in routine.exercises.indexed)
            Text('${i + 1}. ${e.exercise.name}'),
        ],
      ),
    );
  }
}
