import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'exercises_screen.dart';
import 'format_home.dart';
import 'ui.dart';
import 'workout_screen.dart';

/// "52m", or "3h 31m" from one hour.
String _hours(Duration d) => d.inHours > 0 ? '${d.inHours}h ${d.inMinutes % 60}m' : '${d.inMinutes}m';

String _clock(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// A white card with equal columns of a label and a big number.
Widget _totals(List<(String, String)> cells) => AppCard(
      child: Row(spacing: 8, children: [
        for (final (label, value) in cells)
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: AppText.caption),
              const SizedBox(height: 2),
              FittedBox(
                  fit: BoxFit.scaleDown, child: Text(value, style: AppText.stat.copyWith(fontSize: 24, height: 26 / 24))),
            ]),
          ),
      ]),
    );

/// A finished Workout in a list: name, day, duration, Volume and Personal Records. Tap opens it.
class WorkoutRow extends StatelessWidget {
  const WorkoutRow({super.key, required this.app, required this.r});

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
        onTap: () => pushScreen<void>(context, WorkoutDetailScreen(app: app, workoutId: w.id)),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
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

/// All finished Workouts by month, newest first, under the totals of this month.
class WorkoutHistoryScreen extends StatelessWidget {
  const WorkoutHistoryScreen({super.key, required this.app, this.now});

  final AppLayer app;

  /// Test hook for "today".
  final DateTime? now;

  @override
  Widget build(BuildContext context) =>
      AppPage(title: 'Workout history', body: WorkoutHistoryList(app: app, now: now));
}

/// The body of the Workout history: the History tab and [WorkoutHistoryScreen] share it.
class WorkoutHistoryList extends StatelessWidget {
  const WorkoutHistoryList({super.key, required this.app, this.now});

  final AppLayer app;
  final DateTime? now;

  @override
  Widget build(BuildContext context) => LiveQuery<List<RecentWorkout>>(
        listenable: app,
        load: () => app.trainingStats.recent(limit: null),
        builder: (context, snapshot) {
          final all = snapshot.data;
          if (all == null) return const AppLoading();
          if (all.isEmpty) return const Center(child: Text('No finished Workouts yet'));
          final today = now ?? DateTime.now();
          final months = <DateTime, List<RecentWorkout>>{};
          for (final r in all) {
            (months[DateTime(r.workout.startedAt.year, r.workout.startedAt.month)] ??= []).add(r);
          }
          final month = months[DateTime(today.year, today.month)] ?? const <RecentWorkout>[];
          return ListView(padding: const EdgeInsets.all(16), children: [
            _totals([
              ('Workouts', '${month.length}'),
              ('Time', _hours(month.fold(Duration.zero, (t, r) => t + (r.workout.duration ?? Duration.zero)))),
              ('Volume, kg', thousands(month.fold(0.0, (t, r) => t + r.summary.volumeKg))),
            ]),
            for (final MapEntry(key: first, value: rows) in months.entries) ...[
              const SizedBox(height: 8),
              AppSectionLabel('${monthNames[first.month - 1]} ${first.year}'),
              AppGroup(children: [for (final r in rows) WorkoutRow(app: app, r: r)]),
            ],
          ]);
        },
      );
}

/// One past Workout with its Personal Records marked, and "Repeat this workout".
class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  Future<void> _edit(BuildContext context) async {
    final saved = await pushScreen<bool>(context, EditWorkoutScreen(app: app, workoutId: workoutId));
    // False: the Workout was deleted there.
    if (saved == false && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _repeat(BuildContext context) async {
    // Only one Workout runs: open it and say why nothing was repeated.
    final running = await app.workoutLog.activeWorkout();
    final id = running?.id ?? await app.workoutLog.repeatWorkout(workoutId);
    if (!context.mounted) return;
    if (running != null) showToast(context, 'Finish or discard the running workout to repeat this one.');
    pushScreen<void>(context, WorkoutScreen(app: app, workoutId: id));
  }

  /// "80×5", "12 reps", "1.5 min", "40 × 2 km".
  static String _set(WorkoutSet s) {
    final text = [
      if (s.weightKg != null) plainNumber(s.weightKg),
      if (s.reps != null) s.weightKg == null ? '${s.reps} reps' : '${s.reps}',
      if (s.durationSeconds != null) '${plainNumber(s.durationSeconds! / 60)} min',
      if (s.distanceKm != null) '${plainNumber(s.distanceKm)} km',
    ].join('×');
    return s.type == SetType.warmUp ? 'W $text' : text;
  }

  Widget _chip(String text, {bool record = false, Color? fill, Color? ink}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: fill ?? (record ? AppColors.warningTint : AppColors.divider), borderRadius: BorderRadius.circular(8)),
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ink ?? (record ? AppColors.warningInk : AppColors.ink))),
      );

  @override
  Widget build(BuildContext context) => LiveQuery<RecentWorkout?>(
        listenable: app,
        load: () async =>
            (await app.trainingStats.recent(limit: null)).where((r) => r.workout.id == workoutId).firstOrNull,
        builder: (context, snapshot) {
          final r = snapshot.data;
          if (r == null) return const AppLoading();
          final w = r.workout;
          final end = w.startedAt.add(w.duration!);
          final marked = <int>{}; // an Exercise can be in the Workout two times
          Widget exercise(LoggedExercise e) {
            final record = r.records[e.exercise.id];
            final here = record != null && e.sets.any((s) => s.id == record.id) && marked.add(e.exercise.id);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
                Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(e.exercise.name,
                      style: AppText.cardTitle.copyWith(color: AppColors.primaryDark)),
                  if (e.supersetGroup != null)
                    _chip('Superset ${w.supersetLetter(e.supersetGroup!)}',
                        fill: AppColors.supersetTint, ink: AppColors.supersetInk),
                  if (here) _chip('PR ${_set(record)}', record: true),
                ]),
                if (e.note != null) Text(e.note!, style: AppText.bodySmall),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final s in e.sets) _chip(_set(s), record: s.id == record?.id),
                ]),
              ]),
            );
          }

          final kcal = r.summary.caloriesBurnt;
          return AppPage(
            title: w.name,
            actions: [
              AppIconButton(icon: LucideIcons.pencil, tooltip: 'Edit workout', onPressed: () => _edit(context)),
            ],
            footer: AppButton('Repeat this workout', onPressed: () => _repeat(context)),
            body: ListView(padding: const EdgeInsets.all(16), children: [
              Text('${dayLabel(w.startedAt)} · ${_clock(w.startedAt)} – ${_clock(end)}',
                  style: AppText.bodySmall.copyWith(fontSize: 14)),
              const SizedBox(height: 10),
              _totals([
                ('Duration', _hours(w.duration!)),
                ('Volume', thousands(r.summary.volumeKg)),
                ('Sets', '${w.exercises.fold(0, (n, e) => n + e.sets.length)}'),
                ('PRs', '${r.personalRecords}'),
              ]),
              if (w.exercises.isNotEmpty) ...[
                const SizedBox(height: 10),
                AppGroup(children: [for (final e in w.exercises) exercise(e)]),
              ],
              const SizedBox(height: 10),
              Text(
                  'Weights in kg × reps. Warm-up Sets left out of volume.'
                  '${kcal == null ? '' : ' ${thousands(kcal)} kcal burnt.'}',
                  style: AppText.caption),
            ]),
          );
        },
      );
}

class _DraftSet {
  _DraftSet([WorkoutSet? s])
      : type = s?.type ?? SetType.normal,
        weight = TextEditingController(text: plainNumber(s?.weightKg)),
        reps = TextEditingController(text: plainNumber(s?.reps)),
        minutes = TextEditingController(text: plainNumber(s?.durationSeconds == null ? null : s!.durationSeconds! / 60)),
        distance = TextEditingController(text: plainNumber(s?.distanceKm));

  SetType type;
  final TextEditingController weight, reps, minutes, distance;

  _DraftSet copy() {
    final c = _DraftSet();
    c.weight.text = weight.text;
    c.reps.text = reps.text;
    c.minutes.text = minutes.text;
    c.distance.text = distance.text;
    return c;
  }

  static double? _parse(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  SetValues values(ExerciseType t) {
    final m = _parse(minutes);
    return (
      type: type,
      weightKg: t.hasWeight ? _parse(weight) : null,
      reps: t.hasReps ? int.tryParse(reps.text.trim()) : null,
      durationSeconds: t.hasDuration && m != null ? (m * 60).round() : null,
      distanceKm: t.hasDistance ? _parse(distance) : null,
    );
  }

  void dispose() {
    for (final c in [weight, reps, minutes, distance]) {
      c.dispose();
    }
  }
}

typedef _DraftExercise = ({int? id, Exercise exercise, List<_DraftSet> sets});

/// Changes a past Workout: name, date, duration, Sets and Calories Burnt. Nothing is stored until Save.
/// Pops true after Save, false after Delete, null when closed.
class EditWorkoutScreen extends StatefulWidget {
  const EditWorkoutScreen({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  @override
  State<EditWorkoutScreen> createState() => _EditWorkoutScreenState();
}

class _EditWorkoutScreenState extends State<EditWorkoutScreen> {
  final _name = TextEditingController();
  final _minutes = TextEditingController();
  final _kcal = TextEditingController();
  final _exercises = <_DraftExercise>[];
  final _removed = <_DraftSet>[]; // disposed with the screen: their fields can still be in the tree
  Workout? _workout;
  late DateTime _date;
  String _minutesBefore = '', _kcalBefore = '';
  double? _estimate;

  AppLayer get app => widget.app;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final w = await app.workoutLog.workout(widget.workoutId);
    final s = await app.trainingStats.summary(widget.workoutId);
    if (!mounted) return;
    setState(() {
      _workout = w;
      _date = w.startedAt;
      _name.text = w.name;
      _minutes.text = _minutesBefore = w.duration!.inMinutes == 0 ? '' : '${w.duration!.inMinutes}';
      _kcal.text = _kcalBefore = w.caloriesBurntOverride == null ? '' : '${w.caloriesBurntOverride!.round()}';
      _estimate = s.caloriesBurntIsEstimate ? s.caloriesBurnt : null;
      _exercises.addAll([
        for (final e in w.exercises) (id: e.id, exercise: e.exercise, sets: [for (final s in e.sets) _DraftSet(s)]),
      ]);
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _minutes, _kcal]) {
      c.dispose();
    }
    for (final s in [..._removed, for (final e in _exercises) ...e.sets]) {
      s.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final w = _workout!;
    final minutesText = _minutes.text.trim(), kcalText = _kcal.text.trim();
    // An unchanged field keeps the exact stored value, with its seconds.
    final minutes = minutesText == _minutesBefore ? null : int.tryParse(minutesText);
    if (minutesText != _minutesBefore && (minutes == null || minutes < 0)) {
      return showToast(context, 'Type the duration in minutes');
    }
    final kcal = double.tryParse(kcalText);
    if (kcalText.isNotEmpty && (kcal == null || kcal < 0)) return showToast(context, 'Type the calories in kcal');
    final navigator = Navigator.of(context);
    await app.workoutLog.saveWorkout(
      w.id,
      name: _name.text.trim().isEmpty ? 'Workout' : _name.text.trim(),
      startedAt: _date,
      duration: minutes == null ? w.duration! : Duration(minutes: minutes),
      exercises: [
        for (final e in _exercises)
          (id: e.id, exerciseId: e.exercise.id, sets: [for (final s in e.sets) s.values(e.exercise.type)]),
      ],
    );
    if (kcalText != _kcalBefore) await app.workoutLog.setCaloriesBurnt(w.id, kcal);
    navigator.pop(true);
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(context,
        title: 'Delete this Workout?', body: 'Its Sets are deleted too.', confirm: 'Delete', destructive: true);
    if (!ok || !mounted) return;
    final navigator = Navigator.of(context);
    await app.workoutLog.deleteWorkout(widget.workoutId);
    navigator.pop(false);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await pickDate(context,
        title: 'Date', initial: _date, first: DateTime(2000), last: _date.isAfter(now) ? _date : now);
    if (picked == null || !mounted) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute, _date.second));
  }

  Future<void> _addExercise() async {
    final picked = await pushScreen<List<Exercise>>(context, ExercisePicker(app: app));
    if (!mounted) return;
    setState(() => _exercises.addAll([
          for (final e in picked ?? const <Exercise>[]) (id: null, exercise: e, sets: [_DraftSet()]),
        ]));
  }

  Future<void> _exerciseOptions(_DraftExercise e) async {
    final choice = await pickOne<bool>(context, e.exercise.name, [(true, 'Remove Exercise')]);
    if (choice != true || !mounted) return;
    setState(() {
      _removed.addAll(e.sets);
      _exercises.remove(e);
    });
  }

  Future<void> _setType(_DraftSet s) async {
    final type = await pickOne<SetType>(context, 'Set type', [for (final t in SetType.values) (t, t.label)]);
    if (type != null && mounted) setState(() => s.type = type);
  }

  Widget _setRow(_DraftExercise e, int i, String mark) {
    final s = e.sets[i];
    final t = e.exercise.type;
    final fields = [
      if (t.hasWeight) (s.weight, 'Weight', 'KG', true),
      if (t.hasReps) (s.reps, 'Reps', 'REPS', false),
      if (t.hasDuration) (s.minutes, 'Minutes', 'MIN', true),
      if (t.hasDistance) (s.distance, 'Distance', 'KM', true),
    ];
    return Padding(
      key: ObjectKey(s),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(spacing: 8, children: [
        Semantics(
          button: true,
          label: 'Set ${i + 1}, ${s.type.label}. Change set type',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _setType(s),
            child: SizedBox(
              width: 36,
              height: 44,
              child: Center(child: Text(mark, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            ),
          ),
        ),
        for (final (controller, label, hint, decimal) in fields)
          Expanded(
            child: NumInput(
              controller: controller,
              label: '$label, set ${i + 1}',
              placeholder: hint,
              decimal: decimal,
              filled: true,
              onChanged: () {},
            ),
          ),
        AppIconButton(
          icon: LucideIcons.x,
          tooltip: 'Remove set ${i + 1}',
          color: AppColors.inkFaint,
          onPressed: () => setState(() => _removed.add(e.sets.removeAt(i))),
        ),
      ]),
    );
  }

  Widget _exercise(_DraftExercise e) {
    var number = 0;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(e.exercise.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
          ),
          AppIconButton(
            icon: LucideIcons.ellipsis,
            tooltip: '${e.exercise.name} options',
            onPressed: () => _exerciseOptions(e),
          ),
        ]),
        for (final (i, s) in e.sets.indexed)
          _setRow(e, i, s.type.mark ?? '${++number}'),
        const SizedBox(height: 8),
        BlockButton(
          label: '+ Add Set',
          background: AppColors.divider,
          color: AppColors.ink,
          fontSize: 14,
          onTap: () => setState(() => e.sets.add(e.sets.lastOrNull?.copy() ?? _DraftSet())),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Edit workout',
        close: true,
        actions: [
          ShadButton.ghost(
            onPressed: _workout == null ? null : _save,
            child: const Text('Save', style: TextStyle(color: AppColors.primary, fontSize: 15)),
          ),
        ],
        body: _workout == null
            ? const AppLoading()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
                  AppField(label: 'Name', controller: _name),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const Text('Date', style: AppText.label),
                        const SizedBox(height: 6),
                        ShadButton.outline(
                          height: 48,
                          onPressed: _pickDate,
                          child: fitLabel(Text(dayLabel(_date), semanticsLabel: 'Date: ${dayLabel(_date)}')),
                        ),
                      ]),
                    ),
                    Expanded(
                      child: AppField(
                          label: 'Duration', controller: _minutes, unit: 'min', keyboardType: TextInputType.number),
                    ),
                  ]),
                  for (final e in _exercises) KeyedSubtree(key: ObjectKey(e.sets), child: _exercise(e)),
                  AppButton('+ Add Exercise', kind: AppButtonKind.tint, onPressed: _addExercise),
                  AppField(
                    label: 'Calories Burnt',
                    controller: _kcal,
                    unit: 'kcal',
                    placeholder: _estimate == null ? null : '~${_estimate!.round()} (estimate)',
                    keyboardType: TextInputType.number,
                  ),
                  AppButton('Delete workout', kind: AppButtonKind.text, onPressed: _delete),
                ]),
              ),
      );
}
