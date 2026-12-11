import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'exercises_screen.dart';
import 'ui.dart';
import 'workout_screen.dart';

/// Routines: create, start a Workout from one, open to edit.
class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _create(BuildContext context) async {
    final name = await _askName(context, 'New Routine', '');
    if (name != null) await app.routines.create(name);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => FutureBuilder<List<Routine>>(
          future: app.routines.all(),
          builder: (context, snapshot) {
            final list = snapshot.data ?? const <Routine>[];
            return AppPage(
              title: 'Routines',
              fab: ShadIconButton(icon: const Icon(LucideIcons.plus), onPressed: () => _create(context)),
              body: ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final (i, r) in list.indexed)
                    AppTile(
                      title: r.name,
                      subtitle: r.exercises.map((e) => '${e.sets.length} x ${e.exercise.name}').join(' · '),
                      onTap: () => pushScreen<void>(context, RoutineScreen(app: app, routineId: r.id)),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        AppIconButton(
                          icon: LucideIcons.arrowUp,
                          tooltip: 'Move up',
                          onPressed: i == 0 ? null : () => app.routines.move(r.id, i - 1),
                        ),
                        AppIconButton(
                          icon: LucideIcons.arrowDown,
                          tooltip: 'Move down',
                          onPressed: i == list.length - 1 ? null : () => app.routines.move(r.id, i + 1),
                        ),
                        AppIconButton(
                          icon: LucideIcons.play,
                          tooltip: 'Start Workout',
                          onPressed: () async {
                            final navigator = Navigator.of(context);
                            final active = await app.workoutLog.activeWorkout();
                            final id = active?.id ?? await app.workoutLog.startWorkout(routineId: r.id);
                            navigator.push(appRoute<void>(WorkoutScreen(app: app, workoutId: id)));
                          },
                        ),
                      ]),
                    ),
                ],
              ),
            );
          },
        ),
      );
}

/// One Routine: rename, delete, and edit its Exercises and target Sets.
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
                    final name = await _askName(context, 'Rename Routine', r.name);
                    if (name != null) await app.routines.rename(r.id, name);
                  },
                ),
                AppIconButton(
                  icon: LucideIcons.trash2,
                  tooltip: 'Delete Routine',
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await app.routines.delete(r.id);
                    navigator.pop();
                  },
                ),
              ],
              fab: ShadButton(
                leading: const Icon(LucideIcons.plus),
                child: const Text('Add Exercise'),
                onPressed: () async {
                  final picked = await pushScreen<List<Exercise>>(context, ExercisePicker(app: app));
                  for (final e in picked ?? const <Exercise>[]) {
                    await app.routines.addExercise(r.id, e.id);
                  }
                },
              ),
              body: ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final (i, e) in r.exercises.indexed)
                    ShadCard(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Row(children: [
                            Expanded(child: Text(e.exercise.name, style: ShadTheme.of(context).textTheme.large)),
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
                          for (final (n, s) in e.sets.indexed)
                            AppTile(
                              title: 'Set ${n + 1}: ${s.type.label}',
                              subtitle: [
                                if (s.weightKg != null) '${s.weightKg} kg',
                                if (s.reps != null) '${s.reps} reps',
                                if (s.durationSeconds != null) '${s.durationSeconds! ~/ 60} min',
                                if (s.distanceKm != null) '${s.distanceKm} km',
                              ].join(' x '),
                              trailing: AppIconButton(
                                icon: LucideIcons.circleMinus,
                                tooltip: 'Remove Set',
                                onPressed: () => app.routines.removeSet(s.id),
                              ),
                            ),
                          ShadButton.ghost(
                            leading: const Icon(LucideIcons.plus),
                            child: const Text('Add Set'),
                            // shortcut: a new target Set copies the last one; edit by remove and add, upgrade if that annoys.
                            onPressed: () {
                              final last = e.sets.lastOrNull;
                              app.routines.addSet(e.id,
                                  weightKg: last?.weightKg,
                                  reps: last?.reps ?? (e.exercise.type.hasReps ? 8 : null),
                                  durationSeconds: last?.durationSeconds,
                                  distanceKm: last?.distanceKm);
                            },
                          ),
                        ]),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      );
}

Future<String?> _askName(BuildContext context, String title, String initial) {
  final c = TextEditingController(text: initial);
  return showShadDialog<String>(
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
}
