import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'ui.dart';

/// Exercise library: search, filter by muscle and equipment, and add custom Exercises.
class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String _query = '';
  String? _muscle;
  String? _equipment;
  late final _filters =
      Future.wait([widget.app.training.muscles(), widget.app.training.equipment()]);

  /// An empty string means Any.
  Widget _dropdown(String label, List<String> values, String? selected, ValueChanged<String?> onChanged) =>
      Expanded(
        child: ShadSelect<String>(
          key: ValueKey((label, values.length)),
          initialValue: selected ?? '',
          placeholder: Text(label),
          selectedOptionBuilder: (context, v) => Text(v.isEmpty ? '$label: Any' : v),
          options: [
            const ShadOption(value: '', child: Text('Any')),
            for (final v in values) ShadOption(value: v, child: Text(v)),
          ],
          onChanged: (v) => onChanged(v == null || v.isEmpty ? null : v),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Exercises',
      fab: ShadButton(
        leading: const Icon(LucideIcons.plus),
        child: const Text('Custom Exercise'),
        onPressed: () => showShadDialog<void>(
          context: context,
          builder: (_) => _CustomExerciseDialog(app: widget.app),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ShadInput(
              leading: const Icon(LucideIcons.search),
              placeholder: const Text('Search by name'),
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          FutureBuilder(
            future: _filters,
            builder: (context, snapshot) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _dropdown('Muscle', snapshot.data?[0] ?? const [], _muscle,
                      (v) => setState(() => _muscle = v)),
                  const SizedBox(width: 16),
                  _dropdown('Equipment', snapshot.data?[1] ?? const [], _equipment,
                      (v) => setState(() => _equipment = v)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: widget.app,
              builder: (context, _) => FutureBuilder<List<Exercise>>(
                future: widget.app.training
                    .exercises(query: _query, muscle: _muscle, equipment: _equipment),
                builder: (context, snapshot) {
                  final list = snapshot.data;
                  if (list == null) return const AppLoading();
                  return ListView.builder(
                    itemCount: list.length + 1,
                    itemBuilder: (context, i) {
                      if (i == list.length) {
                        return const Padding(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 96),
                          child: Text('Exercises and images: free-exercise-db by yuhonas '
                              '(github.com/yuhonas/free-exercise-db), public domain (Unlicense).'),
                        );
                      }
                      final e = list[i];
                      return ShadItem(
                        media: SizedBox.square(
                          dimension: 48,
                          child: e.images.isEmpty
                              ? const Icon(LucideIcons.dumbbell)
                              : Image.asset(e.images.first, fit: BoxFit.cover, cacheWidth: 96),
                        ),
                        title: Text(e.name),
                        description: Text([e.type.label, ?e.equipment, ...e.primaryMuscles].join(' · ')),
                        onPressed: () => pushScreen<void>(context, _ExerciseDetailScreen(exercise: e)),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseDetailScreen extends StatelessWidget {
  const _ExerciseDetailScreen({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    return AppPage(
      title: e.name,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final path in e.images)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Image.asset(path)),
          Text(e.type.label, style: ShadTheme.of(context).textTheme.large),
          if (e.equipment != null) Text('Equipment: ${e.equipment}'),
          if (e.primaryMuscles.isNotEmpty) Text('Muscles: ${e.primaryMuscles.join(', ')}'),
          if (e.secondaryMuscles.isNotEmpty) Text('Also: ${e.secondaryMuscles.join(', ')}'),
          const SizedBox(height: 16),
          for (final (i, step) in e.instructions.indexed) Text('${i + 1}. $step\n'),
        ],
      ),
    );
  }
}

class _CustomExerciseDialog extends StatefulWidget {
  const _CustomExerciseDialog({required this.app});

  final AppLayer app;

  @override
  State<_CustomExerciseDialog> createState() => _CustomExerciseDialogState();
}

class _CustomExerciseDialogState extends State<_CustomExerciseDialog> {
  final _name = TextEditingController();
  final _equipment = TextEditingController();
  final _muscle = TextEditingController();
  ExerciseType _type = ExerciseType.weightReps;

  @override
  void dispose() {
    for (final c in [_name, _equipment, _muscle]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim().toLowerCase();

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    await widget.app.training.createExercise(
      name: _name.text,
      type: _type,
      equipment: _optional(_equipment),
      muscle: _optional(_muscle),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ShadDialog(
      title: const Text('Custom Exercise'),
      actions: [
        ShadButton.outline(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ShadButton(onPressed: _save, child: const Text('Save')),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          ShadInput(controller: _name, placeholder: const Text('Name')),
          ShadSelect<ExerciseType>(
            initialValue: _type,
            placeholder: const Text('Exercise Type'),
            selectedOptionBuilder: (context, t) => Text(t.label),
            options: [for (final t in ExerciseType.values) ShadOption(value: t, child: Text(t.label))],
            onChanged: (t) => setState(() => _type = t!),
          ),
          ShadInput(controller: _equipment, placeholder: const Text('Equipment (optional)')),
          ShadInput(controller: _muscle, placeholder: const Text('Muscle (optional)')),
        ],
      ),
    );
  }
}
