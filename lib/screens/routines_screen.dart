import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'alert_popup.dart';
import 'exercise_options.dart';
import 'exercises_screen.dart';
import 'sheets.dart';
import 'ui.dart';
import 'workout_screen.dart';

/// The options of a Routine: edit, duplicate, rename and delete.
Future<void> showRoutineOptions(BuildContext context, AppLayer app, Routine r) async {
  final choice = await showAppSheet<String>(context, (context) {
    Widget row(String value, IconData icon, String title) => AppTile(
      icon: icon,
      title: title,
      destructive: value == 'delete',
      trailing: const SizedBox.shrink(),
      onTap: () => Navigator.pop(context, value),
    );
    final sets = r.exercises.fold(0, (n, e) => n + e.sets.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(r.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text('${countOf(r.exercises.length, 'exercise', 'exercises')} · ${countOf(sets, 'set', 'sets')}',
            style: AppText.bodySmall.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        row('edit', LucideIcons.pencil, 'Edit Routine'),
        row('duplicate', LucideIcons.copy, 'Duplicate'),
        row('rename', LucideIcons.textCursorInput, 'Rename'),
        row('delete', LucideIcons.trash2, 'Delete Routine'),
      ],
    );
  });
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'edit':
      await pushScreen<void>(context, RoutineScreen(app: app, routineId: r.id));
    case 'duplicate':
      await app.routines.duplicate(r.id);
    case 'rename':
      final name = await askRoutineName(context, 'Rename Routine', r.name);
      if (name != null) await app.routines.rename(r.id, name);
    case 'delete':
      if (await confirmDeleteRoutine(context, r.name)) await app.routines.delete(r.id);
  }
}

Future<bool> confirmDeleteRoutine(BuildContext context, String name) => showAlertPopup(context,
    icon: popupTrash,
    title: 'Delete $name?',
    body: 'The routine is removed. Workouts you already logged with it stay in your history.',
    confirm: 'Delete Routine',
    destructive: true);

/// The icon picker sheet: a grid of the 12 Routine icons, the [selected] one marked. Returns the picked icon.
Future<RoutineIcon?> pickRoutineIcon(BuildContext context, RoutineIcon selected) => showAppSheet<RoutineIcon>(
      context,
      (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        const Text('Routine icon', style: AppText.sectionTitle),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final i in RoutineIcon.values)
            Semantics(
              button: true,
              selected: i == selected,
              label: 'Icon ${i.name}',
              child: GestureDetector(
                key: ValueKey('routine-icon-${i.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(context, i),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: i == selected ? AppColors.primaryTint : AppColors.divider,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    border: i == selected ? Border.all(color: AppColors.primary, width: 2) : null,
                  ),
                  child: Icon(i.icon, size: 26, color: i == selected ? AppColors.primary : AppColors.ink),
                ),
              ),
            ),
        ]),
      ]),
    );

/// Edit Routine: its name, Exercises in drag order, their rest times and target Sets.
/// Nothing is stored until Save.
class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key, required this.app, required this.routineId});

  final AppLayer app;
  final int routineId;

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  final _name = TextEditingController();
  String _storedName = '';
  RoutineIcon _icon = RoutineIcon.dumbbell;
  Duration _defaultRest = Duration.zero;
  List<RoutineExerciseDraft>? _exercises;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final routine = await widget.app.routines.routine(widget.routineId);
    final settings = await widget.app.settings.read();
    if (!mounted) return;
    setState(() {
      _name.text = _storedName = routine.name;
      _icon = routine.icon;
      _defaultRest = settings.defaultRest;
      _exercises = [for (final e in routine.exercises) RoutineExerciseDraft.of(e)];
    });
  }

  bool _rangeError = false;

  /// Exercises switched to "Range" by hand. One that already has a Max reps is a range too.
  final _rangeOn = <RoutineExerciseDraft>{};

  bool _isRange(RoutineExerciseDraft e) => _rangeOn.contains(e) || e.sets.any((s) => s.maxReps != null);

  void _toggleRange(RoutineExerciseDraft e) => setState(() {
        if (_isRange(e)) {
          _rangeOn.remove(e);
          for (final s in e.sets) {
            s.maxReps = null;
          }
        } else {
          _rangeOn.add(e);
        }
      });

  Future<void> _save() async {
    if (_saving) return;
    if (_exercises!.any((e) => e.sets.any((s) => !s.rangeIsValid))) {
      setState(() => _rangeError = true);
      return;
    }
    if (_exercises!.any((e) => e.sets.any((s) => s.badTime != null))) return showToast(context, setTimeMessage);
    _saving = true;
    final navigator = Navigator.of(context);
    final name = _name.text.trim();
    await widget.app.routines.save(widget.routineId, name: name.isEmpty ? _storedName : name, icon: _icon, exercises: _exercises!);
    navigator.pop(true);
  }

  /// [to] is the index after removal.
  void _move(int from, int to) => setState(() => _exercises!.insert(to, _exercises!.removeAt(from)));

  Future<void> _options(int i) async {
    final list = _exercises!;
    final choice = await pickOne<String>(context, list[i].exercise.name, [
      if (i > 0) ('up', 'Move up'),
      if (i < list.length - 1) ('down', 'Move down'),
      ('remove', 'Remove Exercise'),
    ], destructive: 'remove');
    if (!mounted) return;
    switch (choice) {
      case 'up':
        _move(i, i - 1);
      case 'down':
        _move(i, i + 1);
      case 'remove':
        setState(() => list.removeAt(i));
    }
  }

  Duration _restOf(RoutineExerciseDraft e) =>
      e.rest ?? (e.exercise.restSeconds == null ? _defaultRest : Duration(seconds: e.exercise.restSeconds!));

  Future<void> _pickRest(RoutineExerciseDraft e) async {
    final rest = await pickRestTime(context, e.exercise.name, _restOf(e));
    if (rest == null || !mounted) return;
    // The rest time belongs to the Exercise, so every place of it in the Routine shows it.
    setState(() {
      for (final o in _exercises!) {
        if (o.exercise.id == e.exercise.id) o.rest = rest;
      }
    });
  }

  Future<void> _addExercises() async {
    final picked = await pushScreen<List<Exercise>>(context, ExercisePicker(app: widget.app));
    if (!mounted || picked == null) return;
    setState(() => _exercises!.addAll([for (final e in picked) RoutineExerciseDraft(e)]));
  }

  Widget _card(int i) {
    final e = _exercises![i];
    final t = e.exercise.type;
    // Normal Sets count 1, 2, 3...; warm-up, drop and failure Sets show a letter.
    var number = 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                ReorderableDragStartListener(
                  index: i,
                  child: Semantics(
                    label: 'Drag to reorder ${e.exercise.name}',
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(LucideIcons.gripVertical, size: 20, color: AppColors.inkMuted),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    e.exercise.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                  ),
                ),
                AppIconButton(
                  icon: LucideIcons.ellipsis,
                  tooltip: '${e.exercise.name} options',
                  onPressed: () => _options(i),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pickRest(e),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Rest Timer: ${restLabel(_restOf(e))}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primaryDark),
                      ),
                    ),
                  ),
                ),
                if (t.hasReps)
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _toggleRange(e),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Reps: ${_isRange(e) ? 'Range' : 'Single number'}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primaryDark),
                        ),
                      ),
                    ),
                  ),
                Row(
                  spacing: 8,
                  children: [
                    for (final (n, label) in [
                      'SET',
                      // A Rep Range has two fields, so its one header becomes two.
                      for (final c in setColumns(t)) ...(c.label == 'REPS' && _isRange(e) ? const ['MIN REPS', 'MAX REPS'] : [c.label]),
                      '',
                    ].indexed)
                      _cell(
                        n == 0 || label.isEmpty,
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkMuted),
                        ),
                      ),
                  ],
                ),
                for (final s in e.sets)
                  _TargetSetRow(
                    key: ValueKey((s, _isRange(e))), // a switch rebuilds the row, so no stale Max shows
                    set: s,
                    range: _isRange(e),
                    type: t,
                    number: s.type == SetType.normal ? ++number : null,
                    onTypeChanged: (type) => setState(() => s.type = type),
                    onChanged: () {
                      if (_rangeError) setState(() => _rangeError = false);
                    },
                    onRemove: () => setState(() => e.sets.remove(s)),
                  ),
                if (_rangeError && e.sets.any((s) => !s.rangeIsValid))
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('Max reps must be at least Min reps.', style: TextStyle(color: AppColors.destructive, fontSize: 13)),
                  ),
                const SizedBox(height: 4),
                BlockButton(
                  label: '+ Add Set',
                  background: AppColors.divider,
                  color: AppColors.ink,
                  fontSize: 14,
                  // A new Set starts with the values of the last Set, so the user only changes what differs.
                  onTap: () {
                    final last = e.sets.lastOrNull;
                    setState(() => e.sets.add(RoutineSetDraft(
                        weightKg: last?.weightKg,
                        reps: last?.reps,
                        maxReps: last?.maxReps,
                        durationSeconds: last?.durationSeconds,
                        distanceKm: last?.distanceKm)));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _exercises;
    return AppPage(
      title: 'Edit Routine',
      close: true,
      actions: [
        ShadButton.ghost(
          enabled: list != null,
          onPressed: list == null ? null : _save,
          child: const Text('Save', style: TextStyle(color: AppColors.primary, fontSize: 15)),
        ),
      ],
      body: list == null
          ? const AppLoading()
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  sliver: SliverToBoxAdapter(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 12, children: [
                      Semantics(
                        button: true,
                        label: 'Routine icon',
                        child: GestureDetector(
                          key: const ValueKey('routine-icon-button'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            final picked = await pickRoutineIcon(context, _icon);
                            if (picked != null && mounted) setState(() => _icon = picked);
                          },
                          child: AppIconChip(_icon.icon, size: 40),
                        ),
                      ),
                      Expanded(child: AppField(label: 'Routine name', controller: _name)),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverReorderableList(
                    itemCount: list.length,
                    // onReorderItem gives the index after removal.
                    onReorderItem: _move,
                    itemBuilder: (context, i) => KeyedSubtree(key: ObjectKey(list[i]), child: _card(i)),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: AppButton('+ Add Exercise', kind: AppButtonKind.tint, onPressed: _addExercises),
                  ),
                ),
              ],
            ),
    );
  }
}

/// A column of the target Set table: the Set number and the remove button are 44 wide.
Widget _cell(bool narrow, Widget child) => narrow ? SizedBox(width: 44, child: child) : Expanded(child: child);

/// One target Set: type button, the fields of the Exercise Type and a remove button.
/// Writes each change to the draft [set].
class _TargetSetRow extends StatefulWidget {
  const _TargetSetRow({
    super.key,
    required this.set,
    required this.type,
    required this.number,
    required this.range,
    required this.onTypeChanged,
    required this.onChanged,
    required this.onRemove,
  });

  final RoutineSetDraft set;
  final ExerciseType type;

  /// True for a Rep Range (Min and Max fields); false for one number of reps.
  final bool range;

  /// 1, 2, 3... for normal Sets; null for warm-up, drop and failure Sets.
  final int? number;
  final ValueChanged<SetType> onTypeChanged;

  /// Called after a value of [set] changed.
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  State<_TargetSetRow> createState() => _TargetSetRowState();
}

class _TargetSetRowState extends State<_TargetSetRow> {
  late final _weight = TextEditingController(text: plainNumber(widget.set.weightKg));
  late final _reps = TextEditingController(text: plainNumber(widget.set.reps));
  late final _maxReps = TextEditingController(text: plainNumber(widget.set.maxReps));
  late final _time = TextEditingController(text: widget.set.badTime ?? setTimeText(widget.set.durationSeconds));
  late final _distance = TextEditingController(text: plainNumber(widget.set.distanceKm));

  @override
  void dispose() {
    for (final c in [_weight, _reps, _maxReps, _time, _distance]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseType() async {
    final type = await pickOne<SetType>(context, 'Set type', [for (final s in SetType.values) (s, s.label)],
        selected: widget.set.type);
    if (type != null && mounted) widget.onTypeChanged(type);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.set;
    final t = widget.type;
    final mark = s.type.mark ?? '${widget.number}';
    final fields = <(TextEditingController, String, NumKind, void Function(String))>[
      if (t.hasWeight) (_weight, 'Weight', NumKind.decimal, (v) => s.weightKg = parseNumber(v)),
      if (t.hasReps) (_reps, widget.range ? 'Min reps' : 'Reps', NumKind.whole, (v) => s.reps = int.tryParse(v.trim())),
      if (t.hasReps && widget.range) (_maxReps, 'Max reps', NumKind.whole, (v) => s.maxReps = int.tryParse(v.trim())),
      if (t.hasDuration)
        (
          _time,
          'Time',
          NumKind.time,
          (v) {
            s.badTime = isSetTime(v) ? null : v;
            if (s.badTime == null) s.durationSeconds = parseSetTime(v);
          },
        ),
      if (t.hasDistance) (_distance, 'Distance', NumKind.decimal, (v) => s.distanceKm = parseNumber(v)),
    ];
    return SizedBox(
      height: 48,
      child: Row(
        spacing: 8,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Semantics(
              button: true,
              label: s.type == SetType.normal
                  ? 'Set $mark. Change set type'
                  : 'Set $mark, ${s.type.label.toLowerCase()}. Change set type',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _chooseType,
                child: Center(
                  child: Text(
                    mark,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: s.type == SetType.warmUp ? AppColors.warmUp : AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          for (final (controller, label, kind, write) in fields)
            Expanded(
              child: NumInput(
                controller: controller,
                label: '$label, set $mark',
                placeholder: kind == NumKind.time ? 'm:ss' : '',
                width: double.infinity,
                height: 40,
                kind: kind,
                filled: true,
                onChanged: () {
                  write(controller.text);
                  widget.onChanged();
                },
              ),
            ),
          AppIconButton(
            icon: LucideIcons.x,
            tooltip: 'Remove set $mark',
            color: AppColors.inkMuted,
            onPressed: widget.onRemove,
          ),
        ],
      ),
    );
  }
}

/// Asks for a name, creates the Routine and opens its editor. Leaving without Save deletes it.
Future<void> createRoutine(BuildContext context, AppLayer app) async {
  final name = await askRoutineName(context, 'New Routine', '');
  if (name == null) return;
  final id = await app.routines.create(name);
  if (!context.mounted) return;
  final saved = await pushScreen<bool>(context, RoutineScreen(app: app, routineId: id));
  if (saved != true) await app.routines.delete(id);
}

/// Asks for a Routine name in a dialog. Returns null if cancelled or empty.
Future<String?> askRoutineName(BuildContext context, String title, String initial) async {
  final name = await showInputSheet(context, title: title, initial: initial, placeholder: 'Name', requireText: false);
  return name == null || name.trim().isEmpty ? null : name.trim();
}
