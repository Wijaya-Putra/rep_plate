import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'exercise_options.dart';
import 'exercises_screen.dart';
import 'format_home.dart' show thousands;
import 'routines_screen.dart' show askRoutineName;
import 'ui.dart';
import 'workout_popups.dart';

/// "12min 41s", or "1h 5min" from one hour.
String _duration(Duration d) => d.inHours > 0
    ? '${d.inHours}h ${d.inMinutes % 60}min'
    : '${d.inMinutes}min ${(d.inSeconds % 60).toString().padLeft(2, '0')}s';

String _date(DateTime t) =>
    '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _num(num? v) =>
    v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');

/// The same Set in the last Workout, e.g. "80 kg × 5".
String _previous(WorkoutSet s) => [
  if (s.weightKg != null) '${_num(s.weightKg)} kg',
  if (s.reps != null) '${s.reps}',
  if (s.durationSeconds != null) '${s.durationSeconds! ~/ 60} min',
  if (s.distanceKm != null) '${_num(s.distanceKm)} km',
].join(' × ');

/// One input column of a Set row: header label, flex share, and how it reads and writes a Set.
typedef _Column = ({String label, int flex, double width});

List<_Column> _columns(ExerciseType t) {
  final cols = <_Column>[
    if (t.hasWeight)
      (
        label: t == ExerciseType.weightedBodyweight
            ? '+KG'
            : t == ExerciseType.assistedBodyweight
            ? '-KG'
            : 'KG',
        flex: 22,
        width: 64,
      ),
    if (t.hasReps) (label: 'REPS', flex: 20, width: 56),
    if (t.hasDuration) (label: 'MIN', flex: 22, width: 64),
    if (t.hasDistance) (label: 'KM', flex: 22, width: 64),
  ];
  // One field only: it takes the share of two, so the row keeps its width.
  return cols.length == 1
      ? [(label: cols[0].label, flex: 42, width: 64)]
      : cols;
}

/// A live Workout (with Finish) or a past Workout (with start time and duration edits).
class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  Future<void> _addExercise(BuildContext context) async {
    final picked = await pushScreen<List<Exercise>>(
      context,
      ExercisePicker(app: app),
    );
    for (final e in picked ?? const <Exercise>[]) {
      await app.workoutLog.addExercise(workoutId, e.id);
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showShadDialog<bool>(
      context: context,
      builder: (context) => ShadDialog.alert(
        title: const Text('Delete this Workout?'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.of(context).pop();
    await app.workoutLog.deleteWorkout(workoutId);
  }

  Future<void> _options(BuildContext context, Workout w) async {
    final choice = await pickOne<String>(context, w.name, [
      ('rename', 'Rename workout'),
      ('discard', 'Discard workout'),
    ]);
    if (!context.mounted) return;
    if (choice == 'rename') {
      final name = await askRoutineName(context, 'Rename workout', w.name);
      if (name != null) await app.workoutLog.renameWorkout(workoutId, name);
      return;
    }
    if (choice == 'discard') {
      final ok = await confirmDiscard(context, w);
      if (!ok || !context.mounted) return;
      Navigator.of(context).pop();
      await app.workoutLog.deleteWorkout(workoutId);
    }
  }

  Future<void> _finish(BuildContext context) async {
    final w = await app.workoutLog.workout(workoutId);
    if (!context.mounted) return;
    final unticked = [
      for (final e in w.exercises) ...e.sets.where((s) => !s.done),
    ].length;
    final tickAll = unticked == 0 ? false : await askUnticked(context, unticked);
    if (tickAll == null) return;
    await app.workoutLog.finishWorkout(workoutId, tickAll: tickAll);
    if (!context.mounted) return;
    await showAppSheet<void>(
      context,
      (_) => WorkoutCompleteSheet(app: app, workoutId: workoutId),
    );
    if (context.mounted) Navigator.of(context).pop();
  }

  /// Ticks a Set of the live Workout. A new Personal Record shows a message.
  Future<void> _tick(BuildContext context, int setId, bool done) async {
    await app.workoutLog.tickSet(setId, done: done);
    if (!done) return;
    final record = await app.trainingStats.newRecord(workoutId, setId);
    if (record != null && context.mounted) showNewRecord(context, record);
  }

  Future<void> _editTimes(BuildContext context, Workout w) async {
    final date = await pickDate(
      context,
      title: 'Start date',
      initial: w.startedAt,
      first: DateTime(2000),
      last: DateTime(2100),
    );
    if (date == null || !context.mounted) return;
    final time = await pickTime(context, w.startedAt);
    if (time == null || !context.mounted) return;
    final minutes = await showShadDialog<int>(
      context: context,
      builder: (_) => _MinutesDialog(initial: w.duration!.inMinutes),
    );
    if (minutes == null) return;
    await app.workoutLog.editWorkout(
      workoutId,
      startedAt: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
      duration: Duration(minutes: minutes),
    );
  }

  /// The Superset place of [e]. Supersets are lettered A, B... from the top.
  SupersetPlace? _superset(Workout w, LoggedExercise e) {
    final group = e.supersetGroup;
    if (group == null) return null;
    final groups = {for (final o in w.exercises) ?o.supersetGroup}.toList();
    final i = w.exercises.indexOf(e);
    return (
      letter: String.fromCharCode(65 + groups.indexOf(group)),
      first: w.exercises.indexWhere((o) => o.supersetGroup == group) == i,
      joined: i > 0 && w.exercises[i - 1].supersetGroup == group,
      rest: w.lastOfSuperset(e),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LiveQuery<Workout>(
      listenable: app,
      load: () => app.workoutLog.workout(workoutId).catchError((_) => _deleted),
      builder: (context, snapshot) {
        final w = snapshot.data;
        if (w == null || identical(w, _deleted)) {
          return const AppLoading();
        }
        final live = w.duration == null;
        final list = ColoredBox(
          color: AppColors.card,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _Stats(workout: w),
              if (!live) _CaloriesBurnt(app: app, workoutId: workoutId),
              for (final (i, e) in w.exercises.indexed)
                ExerciseSection(
                  app: app,
                  logged: e,
                  index: i,
                  count: w.exercises.length,
                  onMove: app.workoutLog.moveExercise,
                  onRemove: app.workoutLog.removeExercise,
                  onOptions: live ? () => showExerciseOptions(context, app, w, e) : null,
                  superset: _superset(w, e),
                  onRest: () => showRestSheet(context, app, w.lastOfSuperset(e), forWorkout: live),
                  onNote: () => editNote(context, app, e),
                  onAddSet: app.workoutLog.addSet,
                  onSaveSet: app.workoutLog.updateSet,
                  onRemoveSet: app.workoutLog.removeSet,
                  onTick: live
                      ? (id, {done = true}) => _tick(context, id, done)
                      : app.workoutLog.tickSet,
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: BlockButton(
                  label: '+ Add Exercise',
                  background: AppColors.primaryTint,
                  color: AppColors.primaryDark,
                  fontSize: 15,
                  onTap: () => _addExercise(context),
                ),
              ),
            ],
          ),
        );
        if (!live) {
          return AppPage(
            title: _date(w.startedAt),
            actions: [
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
            body: list,
          );
        }
        return ColoredBox(
          color: AppColors.card,
          child: SafeArea(
            child: Column(
              children: [
                Container(
                  height: 56,
                  padding: const EdgeInsets.only(left: 4, right: 12),
                  child: Row(
                    children: [
                      AppIconButton(
                        icon: LucideIcons.chevronDown,
                        tooltip: 'Minimize workout',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 4),
                      const Expanded(
                        child: Text(
                          'Log Workout',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AppIconButton(
                        icon: LucideIcons.ellipsis,
                        tooltip: 'Workout options',
                        onPressed: () => _options(context, w),
                      ),
                      const SizedBox(width: 4),
                      ShadButton(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        onPressed: () => _finish(context),
                        child: const Text('Finish'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: list,
                  ),
                ),
                _RestBar(app: app),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Marks a Workout that no longer exists (deleted while this screen closes).
final _deleted = Workout(-1, DateTime(0), null, const []);

/// Duration, Volume and Sets of the Workout. Volume and Sets count Sets that are ticked.
class _Stats extends StatelessWidget {
  const _Stats({required this.workout});

  final Workout workout;

  Widget _cell(String label, String value, {Color color = AppColors.ink}) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.caption),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppText.stat.copyWith(
                fontSize: 21,
                height: 22 / 21,
                color: color,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final done = [
      for (final e in workout.exercises) ...e.sets.where((s) => s.done),
    ];
    final volume = done.fold(
      0.0,
      (t, s) => t + (s.weightKg ?? 0) * (s.reps ?? 0),
    );
    final fixed = workout.duration;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        spacing: 12,
        children: [
          fixed != null
              ? _cell(
                  'Duration',
                  _duration(fixed),
                  color: AppColors.primaryDark,
                )
              : Expanded(
                  child: StreamBuilder(
                    stream: Stream<void>.periodic(const Duration(seconds: 1)),
                    builder: (context, _) => Row(
                      children: [
                        _cell(
                          'Duration',
                          _duration(
                            DateTime.now().difference(workout.startedAt),
                          ),
                          color: AppColors.primaryDark,
                        ),
                      ],
                    ),
                  ),
                ),
          _cell('Volume', '${_num(volume.round())} kg'),
          _cell('Sets', '${done.length}'),
        ],
      ),
    );
  }
}

class BlockButton extends StatelessWidget {
  const BlockButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.background,
    required this.color,
    required this.fontSize,
  });

  final String label;
  final VoidCallback onTap;
  final Color background;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.buttonSmall),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    ),
  );
}

/// Saves a Set's type and fields (a null field is cleared).
typedef SaveSet = void Function(int setId,
    {required SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm});

/// Adds a Set to one Exercise of a Workout or Routine.
typedef AddSet = Future<int> Function(int itemId,
    {SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm});

/// Where an Exercise is in its Superset. [first] is its top Exercise, [joined] follows one of the same
/// Superset, [rest] is the Exercise whose rest time runs for the whole Superset.
typedef SupersetPlace = ({String letter, bool first, bool joined, LoggedExercise rest});

/// One Exercise with its Set table. The Workout and the Routine editor both use it.
/// The Routine editor passes no [onTick], so the tick column stays empty.
class ExerciseSection extends StatelessWidget {
  const ExerciseSection({
    super.key,
    required this.app,
    required this.logged,
    required this.index,
    required this.count,
    required this.onMove,
    required this.onRemove,
    required this.onAddSet,
    required this.onSaveSet,
    required this.onRemoveSet,
    required this.onRest,
    this.onOptions,
    this.onNote,
    this.onTick,
    this.superset,
  });

  final AppLayer app;
  final void Function(int itemId, int position) onMove;
  final void Function(int itemId) onRemove;
  final AddSet onAddSet;
  final SaveSet onSaveSet;
  final Future<void> Function(int setId) onRemoveSet;
  final void Function(int setId, {bool done})? onTick;
  final VoidCallback onRest;

  /// Opens the options of a live Workout; null shows the short move and remove menu.
  final VoidCallback? onOptions;

  /// Edits the note; null for a Routine, which has none.
  final VoidCallback? onNote;
  final LoggedExercise logged;
  final int index;
  final int count;

  /// Null when not in a Superset, as in a Routine.
  final SupersetPlace? superset;

  Future<void> _options(BuildContext context) async {
    final choice = await pickOne<String>(context, logged.exercise.name, [
      if (index > 0) ('up', 'Move up'),
      if (index < count - 1) ('down', 'Move down'),
      ('remove', 'Remove Exercise'),
    ]);
    switch (choice) {
      case 'up':
        onMove(logged.id, index - 1);
      case 'down':
        onMove(logged.id, index + 1);
      case 'remove':
        onRemove(logged.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = logged.exercise.type;
    final cols = _columns(type);
    Widget head(String text, int flex) => Expanded(
      flex: flex,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.inkMuted,
          ),
        ),
      ),
    );
    // Normal Sets count 1, 2, 3...; warm-up, drop and failure Sets show a letter.
    final numbers = <int, int>{};
    for (final s in logged.sets.where((s) => s.type == SetType.normal)) {
      numbers[s.id] = numbers.length + 1;
    }
    return Container(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      decoration: BoxDecoration(
        border: index == 0
            ? null
            : Border(
                top: superset?.joined ?? false
                    ? const BorderSide(color: AppColors.supersetTint, width: 2)
                    : const BorderSide(color: AppColors.divider, width: 8),
              ),
      ),
      // Painted over the edge, so the content does not move.
      foregroundDecoration: superset == null
          ? null
          : const BoxDecoration(
              border: Border(left: BorderSide(color: AppColors.superset, width: 4)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 16),
                Expanded(
                  child: Row(
                    spacing: 6,
                    children: [
                      Flexible(
                        child: Text(
                          logged.exercise.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      if (superset != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.supersetTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Superset ${superset!.letter}',
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.supersetInk,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                AppIconButton(
                  icon: LucideIcons.ellipsis,
                  tooltip: '${logged.exercise.name} options',
                  onPressed: onOptions ?? () => _options(context),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
          // A Superset has one rest, shown at its top.
          if (superset?.first ?? true)
            LiveQuery<AppSettings>(
              listenable: app,
              load: app.settings.read,
              builder: (context, snapshot) => Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onRest,
                  child: Container(
                    height: 22,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      spacing: 6,
                      children: [
                        const Icon(
                          LucideIcons.timer,
                          size: 14,
                          color: AppColors.primaryDark,
                        ),
                        Text(
                          'Rest Timer: ${snapshot.hasData ? restLabel((superset?.rest ?? logged).rest ?? snapshot.data!.defaultRest) : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (onNote != null && (logged.note ?? logged.noteHint) != null)
            NoteLine(logged: logged, onTap: onNote!),
          const SizedBox(height: 4),
          SizedBox(
            height: 30,
            child: Row(
              children: [
                head('SET', 14),
                head('PREVIOUS', 30),
                for (final c in cols) head(c.label, c.flex),
                Expanded(
                  flex: 14,
                  child: onTick == null
                      ? const SizedBox.shrink()
                      : const Center(
                          child: Icon(
                            LucideIcons.check,
                            size: 16,
                            color: AppColors.inkMuted,
                          ),
                        ),
                ),
              ],
            ),
          ),
          LiveQuery<List<WorkoutSet>>(
            listenable: app,
            load: () => app.workoutLog.previousSets(logged.exercise.id),
            builder: (context, snapshot) => Column(
              children: [
                for (final (i, s) in logged.sets.indexed)
                  _SetRow(
                    key: ValueKey(s.id),
                    set: s,
                    onSave: onSaveSet,
                    onRemove: onRemoveSet,
                    onTick: onTick,
                    type: type,
                    columns: cols,
                    number: numbers[s.id],
                    previous: (snapshot.data?.length ?? 0) > i
                        ? snapshot.data![i]
                        : null,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: BlockButton(
              label: '+ Add Set',
              background: AppColors.divider,
              color: AppColors.ink,
              fontSize: 14,
              // A new Set starts with the values of the last Set, so the user only changes what differs.
              onTap: () {
                final last = logged.sets.lastOrNull;
                onAddSet(
                  logged.id,
                  weightKg: last?.weightKg,
                  reps: last?.reps,
                  durationSeconds: last?.durationSeconds,
                  distanceKm: last?.distanceKm,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One Set: type button, previous values, the fields of the Exercise Type, and a tick.
/// Saves to the database on each change. The fields keep their text across rebuilds.
class _SetRow extends StatefulWidget {
  const _SetRow({
    super.key,
    required this.set,
    required this.onSave,
    required this.onRemove,
    required this.onTick,
    required this.type,
    required this.columns,
    this.number,
    this.previous,
  });

  final SaveSet onSave;
  final Future<void> Function(int setId) onRemove;
  final void Function(int setId, {bool done})? onTick;
  final WorkoutSet set;
  final ExerciseType type;
  final List<_Column> columns;

  /// 1, 2, 3... for normal Sets; null for warm-up, drop and failure Sets.
  final int? number;

  /// The same Set in the last Workout.
  final WorkoutSet? previous;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  static double? _parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  late final _weight = TextEditingController(text: _num(widget.set.weightKg));
  late final _reps = TextEditingController(text: _num(widget.set.reps));
  late final _minutes = TextEditingController(
    text: _num(
      widget.set.durationSeconds == null
          ? null
          : widget.set.durationSeconds! / 60,
    ),
  );
  late final _distance = TextEditingController(
    text: _num(widget.set.distanceKm),
  );

  @override
  void dispose() {
    for (final c in [_weight, _reps, _minutes, _distance]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save([SetType? type]) {
    final t = widget.type;
    final minutes = _parse(_minutes.text);
    widget.onSave(
      widget.set.id,
      type: type ?? widget.set.type,
      weightKg: t.hasWeight ? _parse(_weight.text) : null,
      reps: t.hasReps ? int.tryParse(_reps.text.trim()) : null,
      durationSeconds: t.hasDuration && minutes != null
          ? (minutes * 60).round()
          : null,
      distanceKm: t.hasDistance ? _parse(_distance.text) : null,
    );
  }

  Future<void> _chooseType() async {
    final choice = await pickOne<Object>(context, 'Set type', [
      for (final s in SetType.values) (s, s.label),
      ('remove', 'Remove Set'),
    ]);
    if (choice is SetType) _save(choice);
    if (choice == 'remove') {
      await widget.onRemove(widget.set.id);
    }
  }

  String get _mark => switch (widget.set.type) {
    SetType.warmUp => 'W',
    SetType.dropSet => 'D',
    SetType.failure => 'F',
    SetType.normal => '${widget.number}',
  };

  @override
  Widget build(BuildContext context) {
    final s = widget.set;
    final p = widget.previous;
    final fields = [
      if (widget.type.hasWeight) (_weight, p?.weightKg, 'Weight', true),
      if (widget.type.hasReps) (_reps, p?.reps, 'Reps', false),
      if (widget.type.hasDuration)
        (
          _minutes,
          p?.durationSeconds == null ? null : p!.durationSeconds! / 60,
          'Minutes',
          true,
        ),
      if (widget.type.hasDistance) (_distance, p?.distanceKm, 'Distance', true),
    ];
    final name = s.type == SetType.warmUp
        ? 'warm-up'
        : s.type.label.toLowerCase();
    return Container(
      height: 44,
      color: s.done ? AppColors.successTint : null,
      child: Row(
        children: [
          Expanded(
            flex: 14,
            child: Semantics(
              button: true,
              label: s.type == SetType.normal
                  ? 'Set $_mark. Change set type'
                  : 'Set $_mark, $name. Change set type',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _chooseType,
                child: Center(
                  child: Text(
                    _mark,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: s.type == SetType.warmUp
                          ? const Color(0xFFC2410C)
                          : AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 30,
            child: Center(
              child: p == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _previous(p),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          for (final (i, f) in fields.indexed)
            Expanded(
              flex: widget.columns[i].flex,
              child: Center(
                child: _NumInput(
                  controller: f.$1,
                  label: '${f.$3}, set $_mark',
                  placeholder: _num(f.$2),
                  width: widget.columns[i].width,
                  decimal: f.$4,
                  filled: !s.done,
                  onChanged: _save,
                ),
              ),
            ),
          Expanded(
            flex: 14,
            child: widget.onTick == null ? const SizedBox.shrink() : Semantics(
              button: true,
              toggled: s.done,
              label: s.done ? 'Set done' : 'Mark set $_mark done',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onTick!(s.id, done: !s.done),
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: s.done ? AppColors.success : AppColors.border,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      LucideIcons.check,
                      size: 18,
                      color: AppColors.card,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A number field of a Set row. Tap focuses it and shows a number keyboard.
/// The placeholder is the value of the same Set in the last Workout.
class _NumInput extends StatefulWidget {
  const _NumInput({
    required this.controller,
    required this.label,
    required this.placeholder,
    required this.width,
    required this.decimal,
    required this.filled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String placeholder;
  final double width;
  final bool decimal;
  final bool filled;
  final VoidCallback onChanged;

  @override
  State<_NumInput> createState() => _NumInputState();
}

class _NumInputState extends State<_NumInput> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _tap() {
    _focus.requestFocus();
    widget.controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.controller.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: 'Inter',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    );
    return Semantics(
      label: widget.label,
      textField: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Container(
          width: widget.width,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.filled ? AppColors.divider : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) => widget.controller.text.isEmpty
                    ? Text(
                        widget.placeholder,
                        style: style.copyWith(color: AppColors.placeholder),
                      )
                    : const SizedBox.shrink(),
              ),
              EditableText(
                controller: widget.controller,
                focusNode: _focus,
                style: style,
                cursorColor: AppColors.primary,
                backgroundCursorColor: AppColors.border,
                selectionColor: AppColors.primary.withValues(alpha: 0.25),
                textAlign: TextAlign.center,
                maxLines: 1,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: widget.decimal,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(widget.decimal ? r'[0-9.,]' : r'[0-9]'),
                  ),
                ],
                onChanged: (_) => widget.onChanged(),
                onTapOutside: (_) => _focus.unfocus(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Workout complete" sheet: totals and a Calories Burnt field filled with the estimate.
class WorkoutCompleteSheet extends StatefulWidget {
  const WorkoutCompleteSheet({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  @override
  State<WorkoutCompleteSheet> createState() => _CompleteSheetState();
}

class _CompleteSheetState extends State<WorkoutCompleteSheet> {
  final _kcal = TextEditingController();
  late final Future<(WorkoutSummary, Workout, int)> _data = () async {
    final app = widget.app;
    final w = await app.workoutLog.workout(widget.workoutId);
    final s = await app.trainingStats.summary(widget.workoutId);
    final prs = (await app.trainingStats.recent(limit: 50))
        .where((r) => r.workout.id == widget.workoutId);
    if (s.caloriesBurnt != null) _kcal.text = '${s.caloriesBurnt!.round()}';
    return (s, w, prs.isEmpty ? 0 : prs.first.personalRecords);
  }();

  @override
  void dispose() {
    _kcal.dispose();
    super.dispose();
  }

  Widget _stat(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppText.stat.copyWith(fontSize: 24, height: 26 / 24),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _data,
    builder: (context, snapshot) {
      final d = snapshot.data;
      if (d == null) return const SizedBox(height: 120, child: AppLoading());
      final (s, w, prs) = d;
      final estimate = s.caloriesBurntIsEstimate
          ? s.caloriesBurnt?.round()
          : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.successTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.check,
                  size: 24,
                  color: Color(0xFF15803D),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Workout complete',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      w.name,
                      style: AppText.bodySmall.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stat('Duration', '${w.duration!.inMinutes} min'),
              _stat('Volume', '${thousands(s.volumeKg)} kg'),
              _stat('Personal Records', '$prs'),
            ],
          ),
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
            Row(
              children: [
                const Icon(
                  LucideIcons.flame,
                  size: 16,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Estimate from duration and your weight: ~$estimate kcal',
                    style: AppText.bodySmall,
                  ),
                ),
                AppButton(
                  'Use estimate',
                  kind: AppButtonKind.text,
                  expand: false,
                  onPressed: () => _kcal.text = '$estimate',
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          AppButton(
            'Save workout',
            onPressed: () async {
              final typed = double.tryParse(_kcal.text.trim());
              if (_kcal.text.trim().isNotEmpty && (typed == null || typed < 0)) {
                return;
              }
              // An unchanged estimate stays an estimate; a typed value replaces it.
              if (typed != null && typed != estimate) {
                await widget.app.workoutLog.setCaloriesBurnt(
                  widget.workoutId,
                  typed,
                );
              }
              if (context.mounted) Navigator.pop(context);
            },
          ),
          const SizedBox(height: 14),
          AppButton(
            'Skip calories',
            kind: AppButtonKind.text,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}

/// Shows Calories Burnt of a finished Workout, marks an estimate, and edits or clears the typed value.
class _CaloriesBurnt extends StatelessWidget {
  const _CaloriesBurnt({required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  Future<void> _edit(BuildContext context, WorkoutSummary s) async {
    final result = await showAppSheet<({double? kcal})>(context, (_) => _KcalSheet(summary: s));
    if (result != null) {
      await app.workoutLog.setCaloriesBurnt(workoutId, result.kcal);
    }
  }

  @override
  Widget build(BuildContext context) => LiveQuery<WorkoutSummary>(
    listenable: app,
    load: () => app.trainingStats.summary(workoutId),
    builder: (context, snapshot) {
      final s = snapshot.data;
      if (s == null) return const SizedBox.shrink();
      final kcal = s.caloriesBurnt;
      return ShadButton.ghost(
        onPressed: () => _edit(context, s),
        child: fitLabel(Text(
          kcal == null
              ? 'Calories Burnt: add'
              : 'Calories Burnt: ${s.caloriesBurntIsEstimate ? '~' : ''}${kcal.round()} kcal'
                    '${s.caloriesBurntIsEstimate ? ' (estimate)' : ''}',
        )),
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
      ShadButton.outline(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      ShadButton(
        onPressed: () {
          final m = int.tryParse(_minutes.text.trim());
          if (m != null && m >= 0) Navigator.pop(context, m);
        },
        child: const Text('Save'),
      ),
    ],
    child: ShadInput(
      controller: _minutes,
      keyboardType: TextInputType.number,
      autofocus: true,
    ),
  );
}

/// Rest timer: shows above the bottom edge while a rest runs. Counts down; -15 s, +15 s or skip.
class _RestBar extends StatelessWidget {
  const _RestBar({required this.app});

  final AppLayer app;

  Widget _button(String label, VoidCallback onTap, {bool light = false}) =>
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: light ? 16 : 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: light ? AppColors.card : AppColors.primaryDark,
              borderRadius: BorderRadius.circular(AppRadius.buttonSmall),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: light ? FontWeight.w700 : FontWeight.w600,
                color: light ? AppColors.primaryDark : AppColors.card,
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final timer = app.restTimer;
    return StreamBuilder(
      stream: Stream<void>.periodic(const Duration(seconds: 1)),
      builder: (context, _) {
        final left = timer.remaining;
        if (left == null) return const SizedBox.shrink();
        final fraction = (left.inMilliseconds / timer.duration.inMilliseconds)
            .clamp(0.0, 1.0);
        return Container(
          color: AppColors.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                alignment: Alignment.centerLeft,
                color: const Color(0xFF1E40AF),
                child: FractionallySizedBox(
                  widthFactor: fraction,
                  child: const SizedBox(
                    height: 4,
                    child: ColoredBox(color: Color(0xFF93C5FD)),
                  ),
                ),
              ),
              Container(
                height: 68,
                padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            left == Duration.zero ? 'Rest over' : 'Rest',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.card,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _mmss(left),
                              style: AppText.stat.copyWith(
                                fontSize: 32,
                                height: 1,
                                color: AppColors.card,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _button(
                      '−15s',
                      () => timer.extend(const Duration(seconds: -15)),
                    ),
                    _button(
                      '+15s',
                      () => timer.extend(const Duration(seconds: 15)),
                    ),
                    _button('Skip', timer.skip, light: true),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _mmss(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Android window flag "keep screen on". Optional: tests have no Android side.
const _screen = OptionalMethodChannel('rep_plate/screen');

/// Shown above the tab bar while a Workout runs. Elapsed time and rest come from timestamps,
/// so they stay right while the Workout screen is closed. Tap reopens the Workout.
class ActiveWorkoutBar extends StatelessWidget {
  const ActiveWorkoutBar({super.key, required this.app});

  final AppLayer app;

  /// The bar lives as long as the app and sees each change, so it also sets "keep screen on".
  Future<Workout?> _load() async {
    final w = await app.workoutLog.activeWorkout();
    _screen.invokeMethod<void>('keepOn', w != null && (await app.settings.read()).keepScreenOn);
    return w;
  }

  @override
  Widget build(BuildContext context) => LiveQuery<Workout?>(
    listenable: app,
    load: _load,
    builder: (context, snapshot) {
      final w = snapshot.data;
      if (w == null) return const SizedBox.shrink();
      // The next Set to do: the first one without a tick.
      final next = w.exercises
          .where((e) => e.sets.any((s) => !s.done))
          .firstOrNull;
      final set = next == null ? 0 : next.sets.indexWhere((s) => !s.done) + 1;
      return Semantics(
        button: true,
        child: GestureDetector(
          key: const Key('active-workout-bar'),
          behavior: HitTestBehavior.opaque,
          onTap: () => pushScreen<void>(
            context,
            WorkoutScreen(app: app, workoutId: w.id),
          ),
          child: Container(
            color: AppColors.ink,
            constraints: const BoxConstraints(minHeight: 60),
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4ADE80),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder(
                    stream: Stream<void>.periodic(const Duration(seconds: 1)),
                    builder: (context, _) {
                      final rest = app.restTimer.remaining;
                      final detail = [
                        if (next != null) ...[
                          next.exercise.name,
                          'Set $set of ${next.sets.length}',
                        ],
                        if (rest != null)
                          rest == Duration.zero
                              ? 'rest over'
                              : 'rest ${_mmss(rest)}',
                      ].join(' · ');
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${w.name} · ${_mmss(DateTime.now().difference(w.startedAt))}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.cardTitle.copyWith(
                              color: AppColors.card,
                            ),
                          ),
                          if (detail.isNotEmpty)
                            Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.bodySmall.copyWith(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.buttonSmall),
                  ),
                  child: const Text(
                    'Resume',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.card,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Edit Calories Burnt of a finished Workout, laid out like the Workout complete sheet.
/// Pops with the typed kcal, or null kcal for "Use estimate".
class _KcalSheet extends StatefulWidget {
  const _KcalSheet({required this.summary});

  final WorkoutSummary summary;

  @override
  State<_KcalSheet> createState() => _KcalSheetState();
}

class _KcalSheetState extends State<_KcalSheet> {
  late final _kcal = TextEditingController(
    text: widget.summary.caloriesBurntIsEstimate ? '' : '${widget.summary.caloriesBurnt?.round()}',
  );

  @override
  void dispose() {
    _kcal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estimate = widget.summary.caloriesBurntIsEstimate ? widget.summary.caloriesBurnt?.round() : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      const Text('Calories Burnt', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      AppField(label: 'Calories Burnt', controller: _kcal, unit: 'kcal', keyboardType: TextInputType.number),
      if (estimate != null) ...[
        const SizedBox(height: 14),
        Row(children: [
          const Icon(LucideIcons.flame, size: 16, color: Color(0xFFB45309)),
          const SizedBox(width: 8),
          Expanded(child: Text('Estimate from duration and your weight: ~$estimate kcal', style: AppText.bodySmall)),
        ]),
      ],
      const SizedBox(height: 14),
      AppButton('Save', onPressed: () {
        final k = double.tryParse(_kcal.text.trim());
        if (k != null && k >= 0) Navigator.pop(context, (kcal: k));
      }),
      const SizedBox(height: 8),
      AppButton('Use estimate', kind: AppButtonKind.text, onPressed: () => Navigator.pop(context, (kcal: null))),
    ]);
  }
}
