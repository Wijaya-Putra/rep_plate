import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'exercises_screen.dart';
import 'ui.dart';

String _num(num? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');

/// Edit Routine: rename, delete, and edit its Exercises and target Sets (weight and reps in place).
class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key, required this.app, required this.routineId});

  final AppLayer app;
  final int routineId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder<Routine>(
          future: app.routines.routine(routineId),
          builder: (context, snapshot) {
            final r = snapshot.data;
            if (r == null) return const AppLoading();
            return AppPage(
              title: r.name,
              actions: [
                AppIconButton(
                  icon: LucideIcons.pencil,
                  tooltip: 'Rename',
                  onPressed: () async {
                    final name = await askRoutineName(context, 'Rename Routine', r.name);
                    if (name != null) await app.routines.rename(r.id, name);
                  },
                ),
                AppIconButton(
                  icon: LucideIcons.trash2,
                  tooltip: 'Delete Routine',
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    final ok = await confirmDialog(context,
                        title: 'Delete ${r.name}?',
                        body: 'The Routine and its target Sets are deleted.',
                        confirm: 'Delete',
                        destructive: true);
                    if (!ok) return;
                    await app.routines.delete(r.id);
                    navigator.pop();
                  },
                ),
              ],
              footer: AppButton('Add Exercise', icon: LucideIcons.plus, onPressed: () async {
                final picked = await pushScreen<List<Exercise>>(context, ExercisePicker(app: app));
                for (final e in picked ?? const <Exercise>[]) {
                  await app.routines.addExercise(r.id, e.id);
                }
              }),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (r.exercises.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('No Exercises yet. Add one to plan its target Sets.', style: AppText.bodySmall),
                    ),
                  for (final (i, e) in r.exercises.indexed) ...[
                    Row(children: [
                      Expanded(child: Text(e.exercise.name, style: AppText.cardTitle)),
                      AppIconButton(
                        icon: LucideIcons.arrowUp,
                        tooltip: 'Move up',
                        onPressed: i == 0 ? null : () => app.routines.moveExercise(e.id, i - 1),
                      ),
                      AppIconButton(
                        icon: LucideIcons.arrowDown,
                        tooltip: 'Move down',
                        onPressed: i == r.exercises.length - 1 ? null : () => app.routines.moveExercise(e.id, i + 1),
                      ),
                      AppIconButton(
                        icon: LucideIcons.x,
                        tooltip: 'Remove Exercise',
                        onPressed: () => app.routines.removeExercise(e.id),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    if (e.sets.isNotEmpty)
                      AppGroup(children: [
                        for (final (n, s) in e.sets.indexed)
                          _TargetSetRow(key: ValueKey(s.id), app: app, set: s, type: e.exercise.type, number: n + 1),
                      ]),
                    AppButton('Add Set', kind: AppButtonKind.text, icon: LucideIcons.plus, small: true, onPressed: () {
                      // A new target Set copies the last one.
                      final last = e.sets.lastOrNull;
                      app.routines.addSet(e.id,
                          weightKg: last?.weightKg,
                          reps: last?.reps ?? (e.exercise.type.hasReps ? 8 : null),
                          durationSeconds: last?.durationSeconds,
                          distanceKm: last?.distanceKm);
                    }),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            );
          },
        ),
      );
}

/// One target Set. Weight and reps edit in place and save on each change.
class _TargetSetRow extends StatefulWidget {
  const _TargetSetRow({super.key, required this.app, required this.set, required this.type, required this.number});

  final AppLayer app;
  final RoutineSet set;
  final ExerciseType type;
  final int number;

  @override
  State<_TargetSetRow> createState() => _TargetSetRowState();
}

class _TargetSetRowState extends State<_TargetSetRow> {
  late final _weight = TextEditingController(text: _num(widget.set.weightKg));
  late final _reps = TextEditingController(text: _num(widget.set.reps));

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _save() => widget.app.routines.updateSet(widget.set.id,
      weightKg: widget.type.hasWeight ? double.tryParse(_weight.text.trim().replaceAll(',', '.')) : widget.set.weightKg,
      reps: widget.type.hasReps ? int.tryParse(_reps.text.trim()) : widget.set.reps);

  Widget _field(TextEditingController c, String label, {required bool decimal}) => SizedBox(
        width: 84,
        child: ShadInput(
          controller: c,
          onChanged: (_) => _save(),
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          trailing: Text(label, style: AppText.caption),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.set;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
      child: Row(spacing: 8, children: [
        SizedBox(
          width: 56,
          child: Text('Set ${widget.number}${s.type == SetType.normal ? '' : '\n${s.type.label}'}', style: AppText.label),
        ),
        const Spacer(),
        if (widget.type.hasWeight) _field(_weight, 'kg', decimal: true),
        if (widget.type.hasReps) _field(_reps, 'reps', decimal: false),
        if (widget.type.hasDuration && s.durationSeconds != null) Text('${s.durationSeconds! ~/ 60} min', style: AppText.body),
        if (widget.type.hasDistance && s.distanceKm != null) Text('${_num(s.distanceKm)} km', style: AppText.body),
        AppIconButton(
          icon: LucideIcons.circleMinus,
          tooltip: 'Remove Set',
          onPressed: () => widget.app.routines.removeSet(s.id),
        ),
      ]),
    );
  }
}

/// Asks for a name, creates the Routine and opens its editor.
Future<void> createRoutine(BuildContext context, AppLayer app) async {
  final name = await askRoutineName(context, 'New Routine', '');
  if (name == null) return;
  final id = await app.routines.create(name);
  if (context.mounted) pushScreen<void>(context, RoutineScreen(app: app, routineId: id));
}

/// Asks for a Routine name in a dialog. Returns null if cancelled or empty.
Future<String?> askRoutineName(BuildContext context, String title, String initial) async {
  final c = TextEditingController(text: initial);
  try {
    return await showShadDialog<String>(
      context: context,
      builder: (context) => ShadDialog(
        title: Text(title),
        actions: [
          ShadButton.outline(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ShadButton(
            onPressed: () => Navigator.pop(context, c.text.trim().isEmpty ? null : c.text.trim()),
            child: const Text('Save'),
          ),
        ],
        child: ShadInput(controller: c, autofocus: true, placeholder: const Text('Name')),
      ),
    );
  } finally {
    c.dispose();
  }
}
