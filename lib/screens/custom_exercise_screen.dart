import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'exercises_screen.dart' show pickLibraryValue;
import 'format_home.dart' show capitalize;
import 'ui.dart';

/// Creates a custom Exercise, or changes [exercise]. Pops with the changed Exercise.
class CustomExerciseScreen extends StatefulWidget {
  const CustomExerciseScreen({super.key, required this.app, this.exercise});

  final AppLayer app;
  final Exercise? exercise;

  @override
  State<CustomExerciseScreen> createState() => _CustomExerciseScreenState();
}

class _CustomExerciseScreenState extends State<CustomExerciseScreen> {
  late final _name = TextEditingController(text: widget.exercise?.name);
  late String? _equipment = widget.exercise?.equipment;
  late String? _muscle = widget.exercise?.primaryMuscles.firstOrNull;
  late final _others = <String>{...?widget.exercise?.secondaryMuscles};
  late ExerciseType _type = widget.exercise?.type ?? ExerciseType.weightReps;
  late var _effort = Effort.ofMet(widget.exercise?.met);
  late final _values = Future.wait([widget.app.training.equipment(), widget.app.training.muscles()]);
  late final _used =
      widget.exercise == null ? Future.value(false) : widget.app.training.isUsed(widget.exercise!.id);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return showToast(context, 'Enter a name');
    final old = widget.exercise;
    final training = widget.app.training;
    final saved = old == null
        ? await training.createExercise(
            name: _name.text,
            type: _type,
            equipment: _equipment,
            muscle: _muscle,
            otherMuscles: _others.toList(),
            effort: _effort,
          )
        : await training.updateExercise(
            old.id,
            name: _name.text,
            type: _type,
            equipment: _equipment,
            muscle: _muscle,
            otherMuscles: _others.toList(),
            effort: _effort,
          );
    if (mounted) Navigator.of(context).pop(saved);
  }

  Widget _labelled(String label, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [Text(label, style: AppText.label), child],
      );

  Widget _select(String label, List<String> values, String? value, ValueChanged<String?> set) {
    final text = value == null ? 'Choose' : capitalize(value);
    Future<void> choose() async {
      final v = await pickLibraryValue(context, values, value, none: 'None');
      if (v != null && mounted) setState(() => set(v.isEmpty ? null : v));
    }

    return _labelled(
      label,
      Semantics(
        button: true,
        label: '$label: $text',
        excludeSemantics: true,
        onTap: choose,
        child: GestureDetector(
          onTap: choose,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.only(left: 14, right: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Expanded(
                child: Text(text,
                    style: value == null ? AppText.input.copyWith(color: AppColors.placeholder) : AppText.input,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.inkMuted),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool on, VoidCallback onTap) => Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: on ? AppColors.primaryTint : AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: on ? AppColors.primary : AppColors.border),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(label,
                  style: AppText.cardTitle.copyWith(fontSize: 14, color: on ? AppColors.primaryDark : AppColors.ink)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => AppPage(
        title: widget.exercise == null ? 'New exercise' : 'Edit exercise',
        close: true,
        footer: AppButton('Save exercise', onPressed: _save),
        body: FutureBuilder(
          future: _values,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const AppLoading();
            final [equipment, muscles] = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
                AppField(label: 'Name', controller: _name, placeholder: 'e.g. Hip Thrust (Machine)'),
                Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 10, children: [
                  Expanded(child: _select('Equipment', equipment, _equipment, (v) => _equipment = v)),
                  Expanded(
                    child: _select('Main muscle', muscles, _muscle, (v) {
                      _muscle = v;
                      _others.remove(v);
                    }),
                  ),
                ]),
                _labelled(
                  'Other muscles',
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final m in muscles)
                      if (m != _muscle)
                        _chip(capitalize(m), _others.contains(m),
                            () => setState(() => _others.contains(m) ? _others.remove(m) : _others.add(m))),
                  ]),
                ),
                _labelled(
                  'What you log',
                  FutureBuilder(
                    future: _used,
                    builder: (context, used) => switch (used.data) {
                      null => const AppLoading(),
                      true => Text('${_type.label}. You cannot change it, because a workout or routine has this exercise.',
                          style: AppText.bodySmall),
                      false => Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final t in ExerciseType.values)
                            _chip(t.label, t == _type, () => setState(() => _type = t)),
                        ]),
                    },
                  ),
                ),
                // Only timed Sets use the Exercise's MET; the rest of a Workout counts at the strength MET.
                if (_type.hasDuration)
                  _labelled(
                    'Effort (sets the MET)',
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: [
                      AppSegmented<Effort>(
                        value: _effort,
                        options: [for (final e in Effort.values) (e, e.label)],
                        onChanged: (e) => setState(() => _effort = e),
                        semanticLabel: 'Effort',
                      ),
                      Text(
                        'MET ${_effort.met}. The app uses it to estimate Calories Burnt for the timed Sets. You choose it once, here. '
                        'Built-in exercises already have theirs.',
                        style: AppText.bodySmall,
                      ),
                    ]),
                  ),
              ]),
            );
          },
        ),
      );
}
