import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';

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

  Widget _dropdown(String label, List<String> values, String? selected, ValueChanged<String?> onChanged) =>
      Expanded(
        child: DropdownButtonFormField<String?>(
          initialValue: selected,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            const DropdownMenuItem(value: null, child: Text('Any')),
            for (final v in values) DropdownMenuItem(value: v, child: Text(v)),
          ],
          onChanged: onChanged,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exercises')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Custom Exercise'),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _CustomExerciseDialog(app: widget.app),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search by name'),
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
                  if (list == null) return const Center(child: CircularProgressIndicator());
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
                      return ListTile(
                        leading: SizedBox.square(
                          dimension: 48,
                          child: e.images.isEmpty
                              ? const Icon(Icons.fitness_center)
                              : Image.asset(e.images.first, fit: BoxFit.cover, cacheWidth: 96),
                        ),
                        title: Text(e.name),
                        subtitle: Text([e.type.label, ?e.equipment, ...e.primaryMuscles].join(' · ')),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => _ExerciseDetailScreen(exercise: e),
                        )),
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
    return Scaffold(
      appBar: AppBar(title: Text(e.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final path in e.images)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Image.asset(path)),
          Text(e.type.label, style: Theme.of(context).textTheme.titleMedium),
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
    return AlertDialog(
      title: const Text('Custom Exercise'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
          DropdownButtonFormField<ExerciseType>(
            initialValue: _type,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Exercise Type'),
            items: [
              for (final t in ExerciseType.values) DropdownMenuItem(value: t, child: Text(t.label)),
            ],
            onChanged: (t) => setState(() => _type = t!),
          ),
          TextField(
              controller: _equipment, decoration: const InputDecoration(labelText: 'Equipment (optional)')),
          TextField(controller: _muscle, decoration: const InputDecoration(labelText: 'Muscle (optional)')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
