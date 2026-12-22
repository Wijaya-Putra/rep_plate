import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'exercise_options.dart';
import 'exercises_screen.dart';
import 'routines_screen.dart' show askRoutineName;
import 'ui.dart';
import 'workout_popups.dart';

/// The same Set in the last Workout, e.g. "80 kg × 5".
String _previous(WorkoutSet s) => setText(s, separator: ' × ', weightUnit: true, repsUnit: false);

/// The previous Set for Set [i] of [sets]: the same place among Sets of the same type, so a warm-up
/// does not shift the numbered Sets.
WorkoutSet? previousFor(List<WorkoutSet> sets, int i, List<WorkoutSet> previous) {
  final n = sets.take(i).where((s) => s.type == sets[i].type).length;
  return previous.where((s) => s.type == sets[i].type).skip(n).firstOrNull;
}

/// One input column of a Set row: header label, flex share and input width.
typedef SetColumn = ({String label, int flex, double width});

/// The input columns of a Set row. The Routine editor uses the labels too.
List<SetColumn> setColumns(ExerciseType t) {
  final cols = <SetColumn>[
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
    if (t.hasDuration) (label: 'TIME', flex: 22, width: 64),
    if (t.hasDistance) (label: 'KM', flex: 22, width: 64),
  ];
  // One field only: it takes the share of two, so the row keeps its width.
  return cols.length == 1
      ? [(label: cols[0].label, flex: 42, width: 64)]
      : cols;
}

/// The Workout in progress, with Finish.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  /// Text that is not a time, by Set id. It is not stored, and it stays here when its row scrolls away.
  final _badTimes = <int, String>{};

  AppLayer get app => widget.app;
  int get workoutId => widget.workoutId;

  Future<void> _addExercise(BuildContext context) async {
    final picked = await pushScreen<List<Exercise>>(
      context,
      ExercisePicker(app: app),
    );
    for (final e in picked ?? const <Exercise>[]) {
      await app.workoutLog.addExercise(workoutId, e.id);
    }
  }

  Future<void> _options(BuildContext context, Workout w) async {
    final choice = await pickOne<String>(context, w.name, [
      ('rename', 'Rename workout'),
      ('discard', 'Discard workout'),
    ], destructive: 'discard');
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
    if (w.exercises.any((e) => e.exercise.type.hasDuration && e.sets.any((s) => _badTimes.containsKey(s.id)))) {
      return showToast(context, setTimeMessage);
    }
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

  /// The Superset place of [e]. Supersets are lettered A, B... from the top.
  SupersetPlace? _superset(Workout w, LoggedExercise e) {
    final group = e.supersetGroup;
    if (group == null) return null;
    final i = w.exercises.indexOf(e);
    return (
      letter: w.supersetLetter(group),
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
        final list = ColoredBox(
          color: AppColors.card,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              for (final (i, e) in w.exercises.indexed)
                ExerciseSection(
                  app: app,
                  logged: e,
                  index: i,
                  count: w.exercises.length,
                  onMove: app.workoutLog.moveExercise,
                  onRemove: app.workoutLog.removeExercise,
                  onOptions: () => showExerciseOptions(context, app, w, e),
                  superset: _superset(w, e),
                  onRest: () => showRestSheet(context, app, w.lastOfSuperset(e), forWorkout: true),
                  onNote: () => editNote(context, app, e),
                  onAddSet: app.workoutLog.addSet,
                  onSaveSet: app.workoutLog.updateSet,
                  onRemoveSet: app.workoutLog.removeSet,
                  onTick: (id, {done = true}) => _tick(context, id, done),
                  badTimes: _badTimes,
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
        return ColoredBox(
          color: AppColors.card,
          child: SafeArea(
            child: AboveKeyboard(builder: (context, roomy) => Column(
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
                _Stats(workout: w),
                Expanded(child: list),
                if (roomy) _RestBar(app: app),
              ],
            )),
          ),
        );
      },
    );
  }
}

/// Marks a Workout that no longer exists (deleted while this screen closes).
final _deleted = Workout(-1, DateTime(0), null, const []);

/// Duration, Volume and Sets of the Workout. Volume and Sets count Sets that are ticked; Volume follows [setVolumeKg].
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
      for (final e in workout.exercises)
        for (final s in e.sets.where((s) => s.done))
          setVolumeKg(e.exercise.type, s.type, weightKg: s.weightKg, reps: s.reps),
    ];
    final volume = done.fold(0.0, (t, v) => t + v);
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
                  formatMmss(fixed),
                  color: AppColors.primaryDark,
                )
              : Expanded(
                  child: StreamBuilder(
                    stream: Stream<void>.periodic(const Duration(seconds: 1)),
                    builder: (context, _) => Row(
                      children: [
                        _cell(
                          'Duration',
                          formatMmss(
                            DateTime.now().difference(workout.startedAt),
                          ),
                          color: AppColors.primaryDark,
                        ),
                      ],
                    ),
                  ),
                ),
          _cell('Volume', '${thousands(volume)} kg'),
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

/// Adds a Set to one Exercise of a Workout.
typedef AddSet = Future<int> Function(int itemId,
    {SetType type, double? weightKg, int? reps, int? durationSeconds, double? distanceKm});

/// Where an Exercise is in its Superset. [first] is its top Exercise, [joined] follows one of the same
/// Superset, [rest] is the Exercise whose rest time runs for the whole Superset.
typedef SupersetPlace = ({String letter, bool first, bool joined, LoggedExercise rest});

/// One Exercise of a Workout with its Set table.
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
    required this.onNote,
    required this.onTick,
    required this.badTimes,
    this.superset,
  });

  final AppLayer app;
  final void Function(int itemId, int position) onMove;
  final void Function(int itemId) onRemove;
  final AddSet onAddSet;
  final SaveSet onSaveSet;
  final Future<void> Function(int setId) onRemoveSet;
  final void Function(int setId, {bool done}) onTick;
  final VoidCallback onRest;

  /// Text of the Sets that is not a time, by Set id. The rows write it.
  final Map<int, String> badTimes;

  /// Opens the options of a live Workout; null shows the short move and remove menu.
  final VoidCallback? onOptions;

  final VoidCallback onNote;
  final LoggedExercise logged;
  final int index;
  final int count;

  /// Null when not in a Superset.
  final SupersetPlace? superset;

  Future<void> _options(BuildContext context) async {
    final choice = await pickOne<String>(context, logged.exercise.name, [
      if (index > 0) ('up', 'Move up'),
      if (index < count - 1) ('down', 'Move down'),
      ('remove', 'Remove Exercise'),
    ], destructive: 'remove');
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
    final cols = setColumns(type);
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
          if ((logged.note ?? logged.noteHint) != null)
            NoteLine(logged: logged, onTap: onNote),
          const SizedBox(height: 4),
          SizedBox(
            height: 30,
            child: Row(
              children: [
                head('SET', 14),
                head('PREVIOUS', 30),
                for (final c in cols) head(c.label, c.flex),
                const Expanded(
                  flex: 14,
                  child: Center(child: Icon(LucideIcons.check, size: 16, color: AppColors.inkMuted)),
                ),
              ],
            ),
          ),
          LiveQuery<List<WorkoutSet>>(
            listenable: app,
            load: () => app.workoutLog.previousSets(logged.exercise.id, loggedId: logged.id),
            builder: (context, snapshot) => Column(
              children: [
                for (final (i, s) in logged.sets.indexed)
                  _SetRow(
                    key: ValueKey(s.id),
                    set: s,
                    onSave: onSaveSet,
                    onRemove: onRemoveSet,
                    onTick: onTick,
                    badTimes: badTimes,
                    type: type,
                    columns: cols,
                    number: numbers[s.id],
                    previous: previousFor(logged.sets, i, snapshot.data ?? const []),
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
    required this.badTimes,
    required this.type,
    required this.columns,
    this.number,
    this.previous,
  });

  final SaveSet onSave;
  final Future<void> Function(int setId) onRemove;
  final void Function(int setId, {bool done}) onTick;
  final Map<int, String> badTimes;
  final WorkoutSet set;
  final ExerciseType type;
  final List<SetColumn> columns;

  /// 1, 2, 3... for normal Sets; null for warm-up, drop and failure Sets.
  final int? number;

  /// The same Set in the last Workout.
  final WorkoutSet? previous;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late final _weight = TextEditingController(text: plainNumber(widget.set.weightKg));
  late final _reps = TextEditingController(text: plainNumber(widget.set.reps));
  late final _time = TextEditingController(text: widget.badTimes[widget.set.id] ?? setTimeText(widget.set.durationSeconds));

  /// The last good time. It stays stored while the text is half typed or bad.
  late int? _seconds = widget.set.durationSeconds;
  late final _distance = TextEditingController(
    text: plainNumber(widget.set.distanceKm),
  );

  @override
  void dispose() {
    for (final c in [_weight, _reps, _time, _distance]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save([SetType? type]) {
    final t = widget.type;
    _seconds = parseSetTime(_time.text) ?? _seconds;
    if (t.hasDuration && !isSetTime(_time.text)) {
      widget.badTimes[widget.set.id] = _time.text;
    } else {
      widget.badTimes.remove(widget.set.id);
    }
    widget.onSave(
      widget.set.id,
      type: type ?? widget.set.type,
      weightKg: t.hasWeight ? parseNumber(_weight.text) : null,
      reps: t.hasReps ? int.tryParse(_reps.text.trim()) : null,
      durationSeconds: t.hasDuration && _time.text.trim().isNotEmpty ? _seconds : null,
      distanceKm: t.hasDistance ? parseNumber(_distance.text) : null,
    );
  }

  Future<void> _chooseType() async {
    final choice = await pickOne<Object>(context, 'Set type', [
      for (final s in SetType.values) (s, s.label),
      ('remove', 'Remove Set'),
    ], selected: widget.set.type, destructive: 'remove');
    if (choice is SetType) _save(choice);
    if (choice == 'remove') {
      await widget.onRemove(widget.set.id);
    }
  }

  void _tick() {
    final done = !widget.set.done;
    if (done && widget.badTimes.containsKey(widget.set.id)) return showToast(context, setTimeMessage);
    widget.onTick(widget.set.id, done: done);
  }

  String get _mark => widget.set.type.mark ?? '${widget.number}';

  @override
  Widget build(BuildContext context) {
    final s = widget.set;
    final p = widget.previous;
    final fields = [
      if (widget.type.hasWeight) (_weight, plainNumber(p?.weightKg), 'Weight', NumKind.decimal),
      if (widget.type.hasReps)
        (
          _reps,
          s.targetMaxReps == null ? plainNumber(p?.reps) : '${s.targetMinReps}-${s.targetMaxReps}',
          'Reps',
          NumKind.whole,
        ),
      if (widget.type.hasDuration)
        (_time, p?.durationSeconds == null ? 'm:ss' : setTimeText(p!.durationSeconds), 'Time', NumKind.time),
      if (widget.type.hasDistance) (_distance, plainNumber(p?.distanceKm), 'Distance', NumKind.decimal),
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
                          ? AppColors.warmUp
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
                child: NumInput(
                  controller: f.$1,
                  label: '${f.$3}, set $_mark',
                  placeholder: f.$2,
                  width: widget.columns[i].width,
                  kind: f.$4,
                  filled: !s.done,
                  onChanged: _save,
                  // Left empty: the old time is gone for good.
                  onLeave: () {
                    if (_time.text.trim().isEmpty) _seconds = null;
                  },
                ),
              ),
            ),
          Expanded(
            flex: 14,
            child: Semantics(
              button: true,
              toggled: s.done,
              label: s.done ? 'Set done' : 'Mark set $_mark done',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tick,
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

/// What the user types in a [NumInput]: a whole number, a decimal number or a time as m:ss.
enum NumKind { whole, decimal, time }

/// A number field of a Set row, also used by the Routine editor. Tap focuses it and shows a number keyboard.
/// The placeholder is the value of the same Set in the last Workout.
/// A [NumKind.time] is typed as m:ss. Bad text turns red and shows a message when the user leaves the field.
class NumInput extends StatefulWidget {
  const NumInput({
    super.key,
    required this.controller,
    required this.label,
    required this.placeholder,
    this.width,
    this.height = 36,
    required this.kind,
    required this.filled,
    required this.onChanged,
    this.onLeave,
  });

  final TextEditingController controller;
  final String label;
  final String placeholder;
  final double? width;
  final double height;
  final NumKind kind;
  final bool filled;
  final VoidCallback onChanged;

  /// Called when the field loses the focus.
  final VoidCallback? onLeave;

  @override
  State<NumInput> createState() => _NumInputState();
}

class _NumInputState extends State<NumInput> {
  final _focus = FocusNode();

  bool get _badTime => widget.kind == NumKind.time && !isSetTime(widget.controller.text);

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  void _focusChanged() {
    if (!mounted) return;
    if (!_focus.hasFocus) {
      widget.onLeave?.call();
      if (_badTime) showToast(context, setTimeMessage);
    }
    setState(() {}); // the color of a bad time
  }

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
    // A time such as 60:00 must fit a narrow column, so its text grows less.
    final scaler = widget.kind == NumKind.time
        ? MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2)
        : MediaQuery.textScalerOf(context);
    final bad = !_focus.hasFocus && _badTime;
    return Semantics(
      label: widget.label,
      textField: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Container(
          width: widget.width,
          height: widget.height,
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
                        textScaler: scaler,
                        style: style.copyWith(color: AppColors.placeholder),
                      )
                    : const SizedBox.shrink(),
              ),
              EditableText(
                controller: widget.controller,
                focusNode: _focus,
                style: bad ? style.copyWith(color: AppColors.destructive) : style,
                textScaler: scaler,
                cursorColor: AppColors.primary,
                backgroundCursorColor: AppColors.border,
                selectionColor: AppColors.primary.withValues(alpha: 0.25),
                textAlign: TextAlign.center,
                maxLines: 1,
                keyboardType: switch (widget.kind) {
                  NumKind.whole => const TextInputType.numberWithOptions(),
                  NumKind.decimal => const TextInputType.numberWithOptions(decimal: true),
                  NumKind.time => mmssKeyboard,
                },
                inputFormatters: [
                  switch (widget.kind) {
                    NumKind.whole => FilteringTextInputFormatter.digitsOnly,
                    NumKind.decimal => FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    NumKind.time => const MmssFormatter(),
                  },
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
  final _duration = TextEditingController();
  String _durationBefore = '';
  bool _badKcal = false;

  /// The estimate for the typed duration; null when the kcal were typed by hand earlier.
  int? _estimate;
  late final Future<(WorkoutSummary, Workout, int)> _data = () async {
    final app = widget.app;
    final w = await app.workoutLog.workout(widget.workoutId);
    final s = await app.trainingStats.summary(widget.workoutId);
    final prs = (await app.trainingStats.recent(limit: 50))
        .where((r) => r.workout.id == widget.workoutId);
    _duration.text = _durationBefore = formatMmss(w.duration!);
    _kcal.text = s.caloriesBurntIsEstimate ? plainNumber(s.caloriesBurnt?.round()) : plainNumber(s.caloriesBurnt);
    if (s.caloriesBurntIsEstimate) _estimate = s.caloriesBurnt?.round();
    return (s, w, prs.isEmpty ? 0 : prs.first.personalRecords);
  }();

  @override
  void initState() {
    super.initState();
    _duration.addListener(_durationChanged);
    _kcal.addListener(() {
      if (_badKcal) setState(() => _badKcal = false);
    });
  }

  /// A valid new duration moves the estimate. The kcal field follows it unless the user typed their own.
  Future<void> _durationChanged() async {
    final time = parseMmss(_duration.text), old = _estimate;
    if (time == null || old == null) return;
    final fresh = await widget.app.trainingStats.estimateFor(widget.workoutId, time);
    if (!mounted || fresh == null || fresh == _estimate) return;
    setState(() {
      final typed = _kcal.text.trim();
      if (typed.isEmpty || typed == '$old') _kcal.text = '$fresh';
      _estimate = fresh;
    });
  }

  /// The typed duration; the stored one of [w] while the text is unchanged. Null, with a message, for bad text.
  Duration? _typedDuration(Workout w) {
    final time = _duration.text == _durationBefore ? w.duration : parseMmss(_duration.text);
    if (time == null) {
      FocusScope.of(context).unfocus(); // the keyboard would cover the message
      showToast(context, durationMessage);
    }
    return time;
  }

  Future<void> _saveDuration(Workout w, Duration time) async {
    if (time != w.duration) await widget.app.workoutLog.setDuration(widget.workoutId, time);
  }

  @override
  void dispose() {
    _kcal.dispose();
    _duration.dispose();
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
      final estimate = _estimate;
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
                  color: AppColors.successDeep,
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
              _stat('Volume', '${thousands(s.volumeKg)} kg'),
              _stat('Personal Records', '$prs'),
            ],
          ),
          const SizedBox(height: 14),
          const ColoredBox(color: AppColors.border, child: SizedBox(height: 1)),
          const SizedBox(height: 14),
          AppField(
            label: 'Duration',
            controller: _duration,
            unit: 'm:ss',
            placeholder: '0:00',
            keyboardType: mmssKeyboard,
            inputFormatters: const [MmssFormatter()],
          ),
          const SizedBox(height: 14),
          AppField(
            label: 'Calories Burnt',
            controller: _kcal,
            unit: 'kcal',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            error: _badKcal ? caloriesMessage : null,
          ),
          if (estimate != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  LucideIcons.flame,
                  size: 16,
                  color: AppColors.warningDeep,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Estimate from the MET of each exercise, its time and your weight: ~${thousands(estimate)} kcal',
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
              final time = _typedDuration(w);
              if (time == null) return;
              final typed = parseNumber(_kcal.text);
              if (_kcal.text.trim().isNotEmpty && (typed == null || typed < 0)) {
                return setState(() => _badKcal = true);
              }
              await _saveDuration(w, time);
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
            onPressed: () async {
              // Skipping leaves the kcal alone; the duration is still kept.
              final time = _typedDuration(w);
              if (time == null) return;
              await _saveDuration(w, time);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      );
    },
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
                color: AppColors.primaryDeep,
                child: FractionallySizedBox(
                  widthFactor: fraction,
                  child: const SizedBox(
                    height: 4,
                    child: ColoredBox(color: AppColors.primarySoft),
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
                            'Rest',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.card,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              formatMmss(left),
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
                    color: AppColors.successBright,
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
                          'rest ${formatMmss(rest)}',
                      ].join(' · ');
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${w.name} · ${formatMmss(DateTime.now().difference(w.startedAt))}',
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
                                color: AppColors.handle,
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
