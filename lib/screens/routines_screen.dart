import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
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
            return Scaffold(
              appBar: AppBar(title: const Text('Routines')),
              floatingActionButton: FloatingActionButton(
                tooltip: 'New Routine',
                onPressed: () => _create(context),
                child: const Icon(Icons.add),
              ),
              body: ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final (i, r) in list.indexed)
                    ListTile(
                      title: Text(r.name),
                      subtitle: Text(r.exercises.map((e) => '${e.sets.length} x ${e.exercise.name}').join(' · '),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => RoutineScreen(app: app, routineId: r.id))),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_upward),
                          tooltip: 'Move up',
                          onPressed: i == 0 ? null : () => app.routines.move(r.id, i - 1),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_downward),
                          tooltip: 'Move down',
                          onPressed: i == list.length - 1 ? null : () => app.routines.move(r.id, i + 1),
                        ),
                        IconButton(
                          icon: const Icon(Icons.play_arrow),
                          tooltip: 'Start Workout',
                          onPressed: () async {
                            final navigator = Navigator.of(context);
                            final active = await app.workoutLog.activeWorkout();
                            final id = active?.id ?? await app.workoutLog.startWorkout(routineId: r.id);
                            navigator.push(MaterialPageRoute<void>(
                                builder: (_) => WorkoutScreen(app: app, workoutId: id)));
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
            if (r == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
            return Scaffold(
              appBar: AppBar(title: Text(r.name), actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Rename',
                  onPressed: () async {
                    final name = await _askName(context, 'Rename Routine', r.name);
                    if (name != null) await app.routines.rename(r.id, name);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: 'Delete Routine',
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await app.routines.delete(r.id);
                    navigator.pop();
                  },
                ),
              ]),
              floatingActionButton: FloatingActionButton.extended(
                icon: const Icon(Icons.add),
                label: const Text('Add Exercise'),
                onPressed: () async {
                  final picked = await Navigator.of(context)
                      .push(MaterialPageRoute<Exercise>(builder: (_) => ExercisePicker(app: app)));
                  if (picked != null) await app.routines.addExercise(r.id, picked.id);
                },
              ),
              body: ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final (i, e) in r.exercises.indexed)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Row(children: [
                            Expanded(child: Text(e.exercise.name, style: Theme.of(context).textTheme.titleMedium)),
                            IconButton(
                              icon: const Icon(Icons.arrow_upward),
                              tooltip: 'Move up',
                              onPressed: i == 0 ? null : () => app.routines.moveExercise(e.id, i - 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.arrow_downward),
                              tooltip: 'Move down',
                              onPressed: i == r.exercises.length - 1 ? null : () => app.routines.moveExercise(e.id, i + 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              tooltip: 'Remove Exercise',
                              onPressed: () => app.routines.removeExercise(e.id),
                            ),
                          ]),
                          for (final (n, s) in e.sets.indexed)
                            ListTile(
                              dense: true,
                              title: Text('Set ${n + 1}: ${s.type.label}'),
                              subtitle: Text([
                                if (s.weightKg != null) '${s.weightKg} kg',
                                if (s.reps != null) '${s.reps} reps',
                                if (s.durationSeconds != null) '${s.durationSeconds! ~/ 60} min',
                                if (s.distanceKm != null) '${s.distanceKm} km',
                              ].join(' x ')),
                              trailing: IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                tooltip: 'Remove Set',
                                onPressed: () => app.routines.removeSet(s.id),
                              ),
                            ),
                          TextButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Add Set'),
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
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(labelText: 'Name')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(context, c.text.trim().isEmpty ? null : c.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
