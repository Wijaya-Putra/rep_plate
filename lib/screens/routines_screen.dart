import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'exercise_options.dart';
import 'exercises_screen.dart';
import 'ui.dart';
import 'workout_screen.dart';

/// Edit Routine: rename, delete, and edit its Exercises and target Sets, laid out like a Workout.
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
              body: ColoredBox(
                color: AppColors.card,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final (i, e) in r.exercises.indexed)
                      ExerciseSection(
                        key: ValueKey(e.id),
                        app: app,
                        logged: LoggedExercise(e.id, e.exercise, [
                          for (final s in e.sets)
                            WorkoutSet(
                                id: s.id,
                                workoutExerciseId: e.id,
                                type: s.type,
                                weightKg: s.weightKg,
                                reps: s.reps,
                                durationSeconds: s.durationSeconds,
                                distanceKm: s.distanceKm,
                                done: false),
                        ]),
                        index: i,
                        count: r.exercises.length,
                        onMove: app.routines.moveExercise,
                        onRemove: app.routines.removeExercise,
                        onRest: () => showRestSheet(context, app, LoggedExercise(e.id, e.exercise, const []),
                            forWorkout: false),
                        onAddSet: app.routines.addSet,
                        onSaveSet: app.routines.updateSet,
                        onRemoveSet: app.routines.removeSet,
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: BlockButton(
                        label: '+ Add Exercise',
                        background: AppColors.primaryTint,
                        color: AppColors.primaryDark,
                        fontSize: 15,
                        onTap: () async {
                          final picked = await pushScreen<List<Exercise>>(context, ExercisePicker(app: app));
                          for (final e in picked ?? const <Exercise>[]) {
                            await app.routines.addExercise(r.id, e.id);
                          }
                        },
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
