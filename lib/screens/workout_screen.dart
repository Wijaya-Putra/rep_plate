import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'ui.dart';

String _duration(Duration d) =>
    d.inHours > 0 ? '${d.inHours} h ${d.inMinutes % 60} min' : '${d.inMinutes} min';

String _date(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _previous(WorkoutSet s) => [
      if (s.weightKg != null) '${s.weightKg} kg',
      if (s.reps != null) '${s.reps} reps',
      if (s.durationSeconds != null) '${s.durationSeconds! ~/ 60} min',
      if (s.distanceKm != null) '${s.distanceKm} km',
    ].join(' x ');

/// A live Workout (with Finish) or a past Workout (with start time and duration edits).
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  Future<void> _addExercise(BuildContext context) async {
    final picked = await pushScreen<Exercise>(context, ExercisePicker(app: app));
    if (picked != null) await app.workoutLog.addExercise(workoutId, picked.id);
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Delete this Workout?'),
        actions: [
          ShadButton.outline(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ShadButton.destructive(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.of(context).pop();
    await app.workoutLog.deleteWorkout(workoutId);
  }

  Future<void> _editTimes(BuildContext context, Workout w) async {
    final date = await pickDate(context,
        title: 'Start date', initial: w.startedAt, first: DateTime(2000), last: DateTime(2100));
    if (date == null || !context.mounted) return;
    final time = await pickTime(context, w.startedAt);
    if (time == null || !context.mounted) return;
    final minutes = await showShadDialog<int>(
        context: context, builder: (_) => _MinutesDialog(initial: w.duration!.inMinutes));
    if (minutes == null) return;
    await app.workoutLog.editWorkout(workoutId,
        startedAt: DateTime(date.year, date.month, date.day, time.hour, time.minute),
        duration: Duration(minutes: minutes));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder<Workout>(
        future: app.workoutLog.workout(workoutId).catchError((_) => _deleted),
        builder: (context, snapshot) {
          final w = snapshot.data;
          if (w == null || identical(w, _deleted)) {
            return const AppLoading();
          }
          final live = w.duration == null;
          return AppPage(
            title: live ? 'Workout' : _date(w.startedAt),
            actions: [
                if (live)
                  ShadButton.ghost(
                    onPressed: () async {
                      await app.workoutLog.finishWorkout(workoutId);
                      if (!context.mounted) return;
                      await showAppSheet<void>(context, (sheet) => _CompleteSheet(app: app, workoutId: workoutId));
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: const Text('Finish'),
                  )
                else
                  AppIconButton(
                    icon: LucideIcons.clock,
                    tooltip: 'Edit start time and duration',
                    onPressed: () => _editTimes(context, w),
                  ),
                AppIconButton(
                  icon: LucideIcons.trash2,
                  tooltip: 'Delete Workout',
                  onPressed: () => _delete(context),
                ),
            ],
            fab: ShadButton(
              leading: const Icon(LucideIcons.plus),
              onPressed: () => _addExercise(context),
              child: const Text('Exercise'),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
              children: [
                if (live) _Elapsed(app: app, startedAt: w.startedAt),
                if (live) _RestBar(app: app),
                if (!live) Text('Duration: ${_duration(w.duration!)}', textAlign: TextAlign.center),
                if (!live) _CaloriesBurnt(app: app, workoutId: workoutId),
                for (final (i, e) in w.exercises.indexed)
                  _ExerciseCard(app: app, logged: e, index: i, count: w.exercises.length),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Marks a Workout that no longer exists (deleted while this screen closes).
final _deleted = Workout(-1, DateTime(0), null, const []);

class _Elapsed extends StatelessWidget {
  const _Elapsed({required this.app, required this.startedAt});

  final AppLayer app;
  final DateTime startedAt;

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: Stream<void>.periodic(const Duration(seconds: 30)),
        builder: (context, _) =>
            Text('Started ${_date(startedAt)} · ${_duration(DateTime.now().difference(startedAt))}',
                textAlign: TextAlign.center),
      );
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.app, required this.logged, required this.index, required this.count});

  final AppLayer app;
  final LoggedExercise logged;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final log = app.workoutLog;
    final type = logged.exercise.type;
    return ShadCard(
      padding: const EdgeInsets.all(8),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(logged.exercise.name, style: ShadTheme.of(context).textTheme.large),
                ),
                AppIconButton(
                  icon: LucideIcons.arrowUp,
                  tooltip: 'Move up',
                  onPressed: index == 0 ? null : () => log.moveExercise(logged.id, index - 1),
                ),
                AppIconButton(
                  icon: LucideIcons.arrowDown,
                  tooltip: 'Move down',
                  onPressed: index == count - 1 ? null : () => log.moveExercise(logged.id, index + 1),
                ),
                AppIconButton(
                  icon: LucideIcons.x,
                  tooltip: 'Remove Exercise',
                  onPressed: () => log.removeExercise(logged.id),
                ),
              ],
            ),
            Text(type.label, style: ShadTheme.of(context).textTheme.muted),
            FutureBuilder<List<WorkoutSet>>(
              future: log.previousSets(logged.exercise.id),
              builder: (context, snapshot) => Column(children: [
                for (final (i, s) in logged.sets.indexed)
                  _SetRow(
                    key: ValueKey(s.id),
                    app: app,
                    set: s,
                    type: type,
                    previous: (snapshot.data?.length ?? 0) > i ? _previous(snapshot.data![i]) : null,
                  ),
              ]),
            ),
            ShadButton.ghost(
              leading: const Icon(LucideIcons.plus, size: 16),
              child: const Text('Add Set'),
              // A new Set starts with the values of the last Set, so the user only changes what differs.
              onPressed: () {
                final last = logged.sets.lastOrNull;
                log.addSet(logged.id,
                    weightKg: last?.weightKg,
                    reps: last?.reps,
                    durationSeconds: last?.durationSeconds,
                    distanceKm: last?.distanceKm);
              },
            ),
          ],
        ),
    );
  }
}

/// One Set: Set Type, the fields of the Exercise Type, a tick, and remove. Saves on each change.
class _SetRow extends StatefulWidget {
  const _SetRow({super.key, required this.app, required this.set, required this.type, this.previous});

  /// The same Set in the last Workout, e.g. "80 kg x 5".
  final String? previous;

  final AppLayer app;
  final WorkoutSet set;
  final ExerciseType type;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  static String _text(num? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');
  static double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  late final _weight = TextEditingController(text: _text(widget.set.weightKg));
  late final _reps = TextEditingController(text: _text(widget.set.reps));
  late final _minutes = TextEditingController(
      text: _text(widget.set.durationSeconds == null ? null : widget.set.durationSeconds! / 60));
  late final _distance = TextEditingController(text: _text(widget.set.distanceKm));
  late SetType _setType = widget.set.type;

  @override
  void dispose() {
    for (final c in [_weight, _reps, _minutes, _distance]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final t = widget.type;
    final minutes = _parse(_minutes.text);
    widget.app.workoutLog.updateSet(widget.set.id,
        type: _setType,
        weightKg: t.hasWeight ? _parse(_weight.text) : null,
        reps: t.hasReps ? _parse(_reps.text)?.round() : null,
        durationSeconds: t.hasDuration && minutes != null ? (minutes * 60).round() : null,
        distanceKm: t.hasDistance ? _parse(_distance.text) : null);
  }

  Widget _field(TextEditingController c, String label) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ShadInput(
            controller: c,
            placeholder: Text(label),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _save(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = widget.type;
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: ShadSelect<SetType>(
            initialValue: _setType,
            selectedOptionBuilder: (context, s) => Text(s.label),
            options: [for (final s in SetType.values) ShadOption(value: s, child: Text(s.label))],
            onChanged: (s) {
              setState(() => _setType = s!);
              _save();
            },
          ),
        ),
        if (widget.previous != null) Text(widget.previous!, style: ShadTheme.of(context).textTheme.muted),
        if (t.hasWeight)
          _field(_weight, t == ExerciseType.assistedBodyweight ? 'Assist kg' : t == ExerciseType.weightedBodyweight ? '+kg' : 'kg'),
        if (t.hasReps) _field(_reps, 'Reps'),
        if (t.hasDuration) _field(_minutes, 'Min'),
        if (t.hasDistance) _field(_distance, 'km'),
        ShadCheckbox(
          value: widget.set.done,
          onChanged: (v) => widget.app.workoutLog.tickSet(widget.set.id, done: v),
        ),
        AppIconButton(
          icon: LucideIcons.circleMinus,
          tooltip: 'Remove Set',
          onPressed: () => widget.app.workoutLog.removeSet(widget.set.id),
        ),
      ],
    );
  }
}

/// "Workout complete" sheet: totals and a Calories Burnt field filled with the estimate.
class _CompleteSheet extends StatefulWidget {
  const _CompleteSheet({required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  @override
  State<_CompleteSheet> createState() => _CompleteSheetState();
}

class _CompleteSheetState extends State<_CompleteSheet> {
  final _kcal = TextEditingController();
  late final Future<(WorkoutSummary, Workout, int)> _data = () async {
    final app = widget.app;
    final w = await app.workoutLog.workout(widget.workoutId);
    final s = await app.trainingStats.summary(widget.workoutId);
    final prs = (await app.trainingStats.recent(limit: 50)).where((r) => r.workout.id == widget.workoutId);
    if (s.caloriesBurnt != null) _kcal.text = '${s.caloriesBurnt!.round()}';
    return (s, w, prs.isEmpty ? 0 : prs.first.personalRecords);
  }();

  @override
  void dispose() {
    _kcal.dispose();
    super.dispose();
  }

  Widget _stat(String label, String value) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppText.caption),
          const SizedBox(height: 2),
          Text(value, style: AppText.stat.copyWith(fontSize: 24, height: 26 / 24)),
        ]),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _data,
        builder: (context, snapshot) {
          final d = snapshot.data;
          if (d == null) return const SizedBox(height: 120, child: AppLoading());
          final (s, w, prs) = d;
          final estimate = s.caloriesBurntIsEstimate ? s.caloriesBurnt?.round() : null;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: AppColors.successTint, shape: BoxShape.circle),
                child: const Icon(LucideIcons.check, size: 24, color: Color(0xFF15803D)),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Workout complete', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('Workout', style: AppText.bodySmall.copyWith(fontSize: 14)),
              ]),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              _stat('Duration', '${w.duration!.inMinutes} min'),
              _stat('Volume', '${s.volumeKg.round()} kg'),
              _stat('PRs', '$prs'),
            ]),
            const SizedBox(height: 14),
            const ColoredBox(color: AppColors.border, child: SizedBox(height: 1)),
            const SizedBox(height: 14),
            AppField(
              label: 'Calories Burnt',
              controller: _kcal,
              unit: 'kcal',
              keyboardType: TextInputType.number,
            ),
            if (estimate != null) ...[
              const SizedBox(height: 14),
              Row(children: [
                const Icon(LucideIcons.flame, size: 16, color: Color(0xFFB45309)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Estimate from duration and your weight: ~$estimate kcal',
                      style: AppText.bodySmall),
                ),
                AppButton('Use estimate',
                    kind: AppButtonKind.text, expand: false, onPressed: () => _kcal.text = '$estimate'),
              ]),
            ],
            const SizedBox(height: 14),
            AppButton('Save workout', onPressed: () async {
              final typed = double.tryParse(_kcal.text.trim());
              if (_kcal.text.trim().isNotEmpty && (typed == null || typed < 0)) return;
              // An unchanged estimate stays an estimate; a typed value replaces it.
              if (typed != null && typed != estimate) await widget.app.workoutLog.setCaloriesBurnt(widget.workoutId, typed);
              if (context.mounted) Navigator.pop(context);
            }),
            const SizedBox(height: 14),
            AppButton('Skip calories', kind: AppButtonKind.text, onPressed: () => Navigator.pop(context)),
          ]);
        },
      );
}

/// Shows Calories Burnt of a finished Workout, marks an estimate, and edits or clears the typed value.
class _CaloriesBurnt extends StatelessWidget {
  const _CaloriesBurnt({required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  Future<void> _edit(BuildContext context, WorkoutSummary s) async {
    final field = TextEditingController(text: s.caloriesBurntIsEstimate ? '' : '${s.caloriesBurnt?.round()}');
    final result = await showShadDialog<({double? kcal})>(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Calories Burnt (kcal)'),
        actions: [
          ShadButton.outline(
              onPressed: () => Navigator.pop(context, (kcal: null)), child: const Text('Use estimate')),
          ShadButton(
            onPressed: () {
              final k = double.tryParse(field.text.trim());
              if (k != null && k >= 0) Navigator.pop(context, (kcal: k));
            },
            child: const Text('Save'),
          ),
        ],
        child: ShadInput(controller: field, keyboardType: TextInputType.number, autofocus: true),
      ),
    );
    field.dispose();
    if (result != null) await app.workoutLog.setCaloriesBurnt(workoutId, result.kcal);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<WorkoutSummary>(
        future: app.trainingStats.summary(workoutId),
        builder: (context, snapshot) {
          final s = snapshot.data;
          if (s == null) return const SizedBox.shrink();
          final kcal = s.caloriesBurnt;
          return ShadButton.ghost(
            onPressed: () => _edit(context, s),
            child: Text(kcal == null
                ? 'Calories Burnt: add'
                : 'Calories Burnt: ${s.caloriesBurntIsEstimate ? '~' : ''}${kcal.round()} kcal'
                    '${s.caloriesBurntIsEstimate ? ' (estimate)' : ''}'),
          );
        },
      );
}

class _MinutesDialog extends StatefulWidget {
  const _MinutesDialog({required this.initial});

  final int initial;

  @override
  State<_MinutesDialog> createState() => _MinutesDialogState();
}

class _MinutesDialogState extends State<_MinutesDialog> {
  late final _minutes = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShadDialog(
        title: const Text('Duration (minutes)'),
        actions: [
          ShadButton.outline(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ShadButton(
            onPressed: () {
              final m = int.tryParse(_minutes.text.trim());
              if (m != null && m >= 0) Navigator.pop(context, m);
            },
            child: const Text('Save'),
          ),
        ],
        child: ShadInput(controller: _minutes, keyboardType: TextInputType.number, autofocus: true),
      );
}

/// Search the Exercise library and pick one.
class ExercisePicker extends StatefulWidget {
  const ExercisePicker({super.key, required this.app});

  final AppLayer app;

  @override
  State<ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<ExercisePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) => AppPage(
        titleWidget: ShadInput(
          autofocus: true,
          placeholder: const Text('Search Exercises'),
          onChanged: (q) => setState(() => _query = q),
        ),
        body: FutureBuilder<List<Exercise>>(
          future: widget.app.training.exercises(query: _query),
          builder: (context, snapshot) {
            final list = snapshot.data;
            if (list == null) return const AppLoading();
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) => AppTile(
                title: list[i].name,
                subtitle: list[i].type.label,
                onTap: () => Navigator.pop(context, list[i]),
              ),
            );
          },
        ),
      );
}

/// Rest timer: counts down, and lets the user change the duration, extend (+30 s) or skip.
class _RestBar extends StatelessWidget {
  const _RestBar({required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) {
    final timer = app.restTimer;
    return StreamBuilder(
      stream: Stream<void>.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        final left = timer.remaining;
        String mmss(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIconButton(
              icon: LucideIcons.minus,
              tooltip: 'Shorter rest (15 s)',
              onPressed: timer.duration.inSeconds <= 15
                  ? null
                  : () => timer.setDuration(timer.duration - const Duration(seconds: 15)),
            ),
            Text(left == null ? 'Rest ${mmss(timer.duration)}' : left == Duration.zero ? 'Rest over' : mmss(left)),
            AppIconButton(
              icon: LucideIcons.plus,
              tooltip: 'Longer rest (15 s)',
              onPressed: () => timer.setDuration(timer.duration + const Duration(seconds: 15)),
            ),
            if (left != null) ...[
              ShadButton.ghost(onPressed: () => timer.extend(const Duration(seconds: 30)), child: const Text('+30 s')),
              ShadButton.ghost(onPressed: timer.skip, child: const Text('Skip')),
            ],
          ],
        );
      },
    );
  }
}

String _mmss(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Shown above the tab bar while a Workout runs. Elapsed time and rest come from timestamps,
/// so they stay right while the Workout screen is closed. Tap reopens the Workout.
class ActiveWorkoutBar extends StatelessWidget {
  const ActiveWorkoutBar({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder<Workout?>(
          future: app.workoutLog.activeWorkout(),
          builder: (context, snapshot) {
            final w = snapshot.data;
            if (w == null) return const SizedBox.shrink();
            final theme = ShadTheme.of(context);
            return GestureDetector(
              key: const Key('active-workout-bar'),
              behavior: HitTestBehavior.opaque,
              onTap: () => pushScreen<void>(context, WorkoutScreen(app: app, workoutId: w.id)),
              child: Container(
                color: theme.colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: StreamBuilder(
                  stream: Stream<void>.periodic(const Duration(seconds: 1)),
                  builder: (context, _) {
                    final rest = app.restTimer.remaining;
                    return DefaultTextStyle(
                      style: TextStyle(color: theme.colorScheme.primaryForeground),
                      child: Row(children: [
                        Icon(LucideIcons.dumbbell, size: 16, color: theme.colorScheme.primaryForeground),
                        const SizedBox(width: 8),
                        Text('Workout ${_mmss(DateTime.now().difference(w.startedAt))}'),
                        const Spacer(),
                        if (rest != null) Text(rest == Duration.zero ? 'Rest over' : 'Rest ${_mmss(rest)}'),
                      ]),
                    );
                  },
                ),
              ),
            );
          },
        ),
      );
}
