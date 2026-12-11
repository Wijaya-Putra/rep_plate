import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'exercises_screen.dart';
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

String _kg(double v) => '${v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1)} kg';

String _day(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class _Stats {
  _Stats(this.volumes, this.records);
  final List<(DateTime, double)> volumes; // oldest first
  final List<(Exercise, PersonalRecords)> records;
}

/// Volume per Workout and Personal Records per Exercise. Warm-up Sets are left out by [TrainingStats].
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key, required this.app});
  final AppLayer app;

  Future<_Stats> _load() async {
    final past = await app.workoutLog.pastWorkouts();
    final volumes = <(DateTime, double)>[];
    final exercises = <int, Exercise>{};
    for (final w in past.reversed) {
      volumes.add((w.startedAt, (await app.trainingStats.summary(w.id)).volumeKg));
      for (final e in w.exercises) {
        exercises[e.exercise.id] = e.exercise;
      }
    }
    return _Stats(volumes.length > 12 ? volumes.sublist(volumes.length - 12) : volumes, [
      for (final e in exercises.values) (e, await app.trainingStats.records(e.id)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder<_Stats>(
          future: _load(),
          builder: (context, snapshot) {
            final s = snapshot.data;
            if (s == null) return const Center(child: CircularProgressIndicator());
            if (s.volumes.isEmpty) return const Center(child: Text('No finished Workouts yet'));
            return ListView(padding: const EdgeInsets.all(16), children: [
              ShadCard(
                title: const Text('Volume per Workout'),
                description: Text('Last ${s.volumes.length} Workouts, Warm-up Sets left out'),
                child: SizedBox(
                  height: 180,
                  child: BarChart(BarChartData(
                    titlesData: const FlTitlesData(show: false),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: [
                      for (final (i, v) in s.volumes.indexed)
                        BarChartGroupData(x: i, barRods: [
                          BarChartRodData(toY: v.$2, color: theme.colorScheme.primary, width: 14),
                        ]),
                    ],
                  )),
                ),
              ),
              const SizedBox(height: 16),
              Text('Personal Records', style: theme.textTheme.h4),
              for (final (e, r) in s.records)
                ShadCard(
                  title: Text(e.name),
                  description: Text([
                    if (r.bestWeightKg != null) 'Best weight ${_kg(r.bestWeightKg!)}',
                    if (r.bestOneRepMaxKg != null) 'Est. 1RM ${_kg(r.bestOneRepMaxKg!)}',
                    if (r.bestSetVolumeKg != null) 'Best Set Volume ${_kg(r.bestSetVolumeKg!)}',
                    if (r.bestWeightKg == null) 'Most reps ${r.mostRepsAtWeight.values.fold(0, (a, b) => a > b ? a : b)}',
                  ].join(' · ')),
                ),
            ]);
          },
        ),
      ),
    );
  }
}

class _DayData {
  _DayData(this.workoutDays, this.foodDays);
  final Set<DateTime> workoutDays, foodDays;
}

/// A month grid. Days with a Workout or food log have a dot. Tap a day to see it.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key, required this.app, this.initialMonth});
  final AppLayer app;
  final DateTime? initialMonth;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _month = DateTime((widget.initialMonth ?? DateTime.now()).year, (widget.initialMonth ?? DateTime.now()).month);
  DateTime? _selected;

  static DateTime _d(DateTime t) => DateTime(t.year, t.month, t.day);

  Future<_DayData> _load() async => _DayData(
        {for (final w in await widget.app.workoutLog.pastWorkouts()) _d(w.startedAt)},
        {for (final f in await widget.app.foodLog.month(_month)) f.day},
      );

  Future<List<String>> _lines(DateTime day) async {
    final app = widget.app;
    return [
      for (final w in await app.workoutLog.pastWorkouts())
        if (_d(w.startedAt) == day)
          'Workout: ${w.exercises.map((e) => e.exercise.name).join(', ')} · '
              '${_kg((await app.trainingStats.summary(w.id)).volumeKg)} Volume',
      if ((await app.foodLog.entries(day)).isNotEmpty) 'Food: ${await app.foodLog.dayLine(day)}',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final lead = DateTime(_month.year, _month.month).weekday - 1; // Monday first
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: ListenableBuilder(
        listenable: widget.app,
        builder: (context, _) => FutureBuilder<_DayData>(
          future: _load(),
          builder: (context, snapshot) {
            final data = snapshot.data;
            return ListView(padding: const EdgeInsets.all(16), children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                ShadIconButton.ghost(
                  icon: const Icon(LucideIcons.chevronLeft),
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                ),
                Text('${_month.year}-${_month.month.toString().padLeft(2, '0')}', style: theme.textTheme.h4),
                ShadIconButton.ghost(
                  icon: const Icon(LucideIcons.chevronRight),
                  onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                ),
              ]),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final h in const ['M', 'T', 'W', 'T', 'F', 'S', 'S']) Center(child: Text(h)),
                  for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                  for (var n = 1; n <= count; n++) _cell(theme, data, DateTime(_month.year, _month.month, n)),
                ],
              ),
              if (_selected != null)
                FutureBuilder<List<String>>(
                  future: _lines(_selected!),
                  builder: (context, snapshot) => Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: ShadCard(
                      title: Text(_day(_selected!)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (final l in snapshot.data ?? const <String>[]) Text(l),
                        if (snapshot.data?.isEmpty ?? false) const Text('Nothing logged'),
                      ]),
                    ),
                  ),
                ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _cell(ShadThemeData theme, _DayData? data, DateTime day) {
    final marked = (data?.workoutDays.contains(day) ?? false) || (data?.foodDays.contains(day) ?? false);
    return GestureDetector(
      key: ValueKey('day-${_day(day)}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = day),
      child: Container(
        decoration: BoxDecoration(
          border: day == _selected ? Border.all(color: theme.colorScheme.primary) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${day.day}'),
          if (marked)
            Container(
              key: ValueKey('mark-${_day(day)}'),
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
            ),
        ]),
      ),
    );
  }
}
