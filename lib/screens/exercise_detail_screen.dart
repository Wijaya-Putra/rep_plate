import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'custom_exercise_screen.dart';
import 'format_home.dart';
import 'ui.dart';

String _kg(double v) => '${plainNumber(v)} kg';

/// A Set such as "80×5", "12 reps" or "5 km × 25 min".
String _setText(WorkoutSet s) => s.weightKg != null && s.reps != null
    ? '${plainNumber(s.weightKg!)}×${s.reps}'
    : [
        if (s.weightKg != null) _kg(s.weightKg!),
        if (s.reps != null) '${s.reps} reps',
        if (s.distanceKm != null) '${plainNumber(s.distanceKm!)} km',
        if (s.durationSeconds != null) '${formatAmount(s.durationSeconds! / 60)} min',
      ].join(' × ');

enum _View { history, records, howTo }

/// One Exercise: its History, Records and How to.
class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen({super.key, required this.app, required this.exercise});

  final AppLayer app;
  final Exercise exercise;

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  static const _shown = 8;

  _View _view = _View.history;

  late Exercise _exercise = widget.exercise;

  Future<void> _edit() async {
    final saved = await pushScreen<Exercise>(context, CustomExerciseScreen(app: widget.app, exercise: _exercise));
    if (saved != null && mounted) setState(() => _exercise = saved);
  }

  Future<void> _delete() async {
    const used = 'A workout or routine has this exercise. You cannot delete it.';
    final training = widget.app.training;
    if (await training.isUsed(_exercise.id)) {
      if (mounted) showToast(context, used);
      return;
    }
    if (!mounted) return;
    final yes = await confirmDialog(context,
        title: 'Delete exercise?', body: _exercise.name, confirm: 'Delete', destructive: true);
    if (!yes) return;
    final deleted = await training.deleteExercise(_exercise.id);
    if (!mounted) return;
    if (!deleted) return showToast(context, used);
    Navigator.of(context).pop();
  }

  Future<(List<ExerciseSession>, PersonalRecords)> _load() async {
    final stats = widget.app.trainingStats;
    return (await stats.history(_exercise.id), await stats.records(_exercise.id));
  }

  @override
  Widget build(BuildContext context) {
    final e = _exercise;
    final about = [
      if (e.primaryMuscles.isNotEmpty) capitalize(e.primaryMuscles.join(', ')),
      if (e.equipment != null) capitalize(e.equipment!),
      if (e.secondaryMuscles.isNotEmpty) 'also works ${e.secondaryMuscles.join(', ')}',
    ].join(' · ');
    return AppPage(
      title: e.name,
      actions: [
        // Only your own Exercises: a built-in one has a sourceId.
        if (e.sourceId == null) ...[
          AppIconButton(icon: LucideIcons.pencil, tooltip: 'Edit exercise', onPressed: _edit),
          AppIconButton(icon: LucideIcons.trash2, tooltip: 'Delete exercise', onPressed: _delete),
        ],
      ],
      body: LiveQuery(
        listenable: widget.app,
        load: _load,
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) return const AppLoading();
          final (history, records) = data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (about.isNotEmpty) ...[
                Text(about, style: AppText.bodySmall.copyWith(fontSize: 14)),
                const SizedBox(height: 10),
              ],
              AppSegmented<_View>(
                semanticLabel: 'View',
                value: _view,
                options: const [(_View.history, 'History'), (_View.records, 'Records'), (_View.howTo, 'How to')],
                onChanged: (v) => setState(() => _view = v),
              ),
              const SizedBox(height: 10),
              ...switch (_view) {
                _View.history => _history(history, records),
                _View.records => _records(records),
                _View.howTo => _howTo(),
              },
            ],
          );
        },
      ),
    );
  }

  Widget _empty(String title, String body) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4, children: [
          Text(title, style: AppText.cardTitle),
          Text(body, style: AppText.bodySmall),
        ]),
      );

  Widget _stat(String label, String value) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
          Text(label, style: AppText.caption),
          FittedBox(fit: BoxFit.scaleDown, child: AppStat(value, size: 24)),
        ]),
      );

  List<Widget> _history(List<ExerciseSession> history, PersonalRecords records) {
    if (history.isEmpty) {
      return [_empty('No sessions yet', 'Finish a workout with this exercise to see your progress here.')];
    }
    final oneRepMax = records.bestOneRepMaxKg;
    final tops = history.map((h) => h.topWeightKg).nonNulls.take(_shown).toList().reversed.toList();
    return [
      AppCard(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
          _stat('Best set', records.bestSet == null ? '–' : _setText(records.bestSet!)),
          _stat('Est. 1RM', oneRepMax == null ? '–' : '${oneRepMax.round()} kg'),
          _stat('Sessions', '${history.length}'),
        ]),
      ),
      const SizedBox(height: 10),
      if (tops.length > 1) ...[
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              const Text('Top set weight', style: AppText.cardTitle),
              Text('kg · last ${tops.length}', style: AppText.caption),
            ]),
            const SizedBox(height: 10),
            Semantics(
              container: true,
              image: true,
              label: 'Top set weight went from ${_kg(tops.first)} to ${_kg(tops.last)} over ${tops.length} sessions',
              child: SizedBox(height: 100, child: CustomPaint(painter: _LinePainter(tops))),
            ),
          ]),
        ),
        const SizedBox(height: 10),
      ],
      const AppSectionLabel('Recent sessions'),
      AppGroup(children: [
        for (final h in history.take(_shown))
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
                Text('${dayLabel(h.startedAt)} · ${h.name}', style: AppText.cardTitle.copyWith(fontSize: 14)),
                Text(h.sets.map(_setText).where((s) => s.isNotEmpty).join(' · '),
                    style: AppText.bodySmall.copyWith(fontSize: 14)),
              ]),
            ),
          ),
      ]),
    ];
  }

  Widget _value(String text) => Text(text, style: AppText.body.copyWith(fontWeight: FontWeight.w700));

  List<Widget> _records(PersonalRecords r) {
    if (r.bestSet == null && r.bestWeightKg == null) {
      return [_empty('No records yet', 'Finish a workout with this exercise to set your first record.')];
    }
    final weights = r.mostRepsAtWeight.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      AppGroup(children: [
        if (r.bestSet != null) AppTile(title: 'Best set', trailing: _value(_setText(r.bestSet!))),
        if (r.bestWeightKg != null)
          AppTile(
              title: _exercise.type == ExerciseType.assistedBodyweight ? 'Lowest assistance' : 'Heaviest weight',
              trailing: _value(_kg(r.bestWeightKg!))),
        if (r.bestOneRepMaxKg != null)
          AppTile(title: 'Estimated 1-Rep Max', trailing: _value('${r.bestOneRepMaxKg!.round()} kg')),
        if (r.bestSetVolumeKg != null)
          AppTile(title: 'Most Volume in one set', trailing: _value('${thousands(r.bestSetVolumeKg!)} kg')),
      ]),
      if (_exercise.type.hasWeight && weights.isNotEmpty) ...[
        const SizedBox(height: 10),
        const AppSectionLabel('Most reps at each weight'),
        AppGroup(children: [
          for (final kg in weights) AppTile(title: _kg(kg), trailing: _value('${r.mostRepsAtWeight[kg]} reps')),
        ]),
      ],
      const SizedBox(height: 10),
      const Text('Warm-up sets do not count.', style: AppText.caption),
    ];
  }

  List<Widget> _howTo() {
    final e = _exercise;
    return [
      for (final path in e.images)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ClipRRect(borderRadius: BorderRadius.circular(AppRadius.card), child: Image.asset(path)),
        ),
      AppGroup(children: [AppTile(title: 'What you log', subtitle: e.type.label)]),
      const SizedBox(height: 10),
      AppCard(
        child: e.instructions.isEmpty
            ? const Text('No instructions for this exercise.', style: AppText.bodySmall)
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
                for (final (i, step) in e.instructions.indexed) Text('${i + 1}. $step', style: AppText.body),
              ]),
      ),
    ];
  }
}

/// [values] as dots at equal distances, with a line through them.
class _LinePainter extends CustomPainter {
  _LinePainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce((a, b) => a < b ? a : b), hi = values.reduce((a, b) => a > b ? a : b);
    final points = [
      for (final (i, v) in values.indexed)
        Offset(12 + (size.width - 24) * i / (values.length - 1),
            hi == lo ? size.height / 2 : size.height * (0.8 - 0.6 * (v - lo) / (hi - lo))),
    ];
    final paint = Paint()..color = AppColors.primary;
    for (final p in points) {
      canvas.drawCircle(p, 3.5, paint);
    }
    canvas.drawPath(
        Path()..addPolygon(points, false),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.values != values;
}
