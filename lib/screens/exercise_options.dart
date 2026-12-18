import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'format_home.dart' show capitalize;
import 'ui.dart';

/// The options of one Exercise of the Workout in progress.
Future<void> showExerciseOptions(BuildContext context, AppLayer app, Workout workout, LoggedExercise e) async {
  final defaultRest = (await app.settings.read()).defaultRest;
  if (!context.mounted) return;
  final rested = workout.lastOfSuperset(e);
  // The Exercises that are not yet in the Superset of this one.
  final others = [
    for (final o in workout.exercises)
      if (o.id != e.id && (e.supersetGroup == null || o.supersetGroup != e.supersetGroup)) (o.id, o.exercise.name),
  ];
  final choice = await showAppSheet<String>(context, (context) {
    Widget row(String value, IconData icon, String title, {String? subtitle}) => AppTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      destructive: value == 'remove',
      trailing: const SizedBox.shrink(),
      onTap: () => Navigator.pop(context, value),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(e.exercise.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        row('replace', LucideIcons.arrowLeftRight, 'Replace exercise'),
        row('reorder', LucideIcons.arrowUpDown, 'Reorder exercises'),
        if (others.isNotEmpty) row('superset', LucideIcons.plus, 'Add to superset'),
        if (e.supersetGroup != null) row('unlink', LucideIcons.minus, 'Remove from superset'),
        row('rest', LucideIcons.timer, 'Rest Timer', subtitle: restLabel(rested.rest ?? defaultRest)),
        row('note', LucideIcons.stickyNote, e.note == null ? 'Add a note' : 'Edit note'),
        row('remove', LucideIcons.trash2, 'Remove exercise'),
      ],
    );
  });
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'replace':
      await pushScreen<void>(context, ReplaceExerciseScreen(app: app, logged: e));
    case 'reorder':
      await pushScreen<void>(context, ReorderExercisesScreen(app: app, workoutId: workout.id));
    case 'superset':
      final other = await pickOne<int>(context, 'Add to superset', others);
      if (other != null) await app.workoutLog.linkSuperset(e.id, other);
    case 'unlink':
      await app.workoutLog.unlinkSuperset(e.id);
    case 'rest':
      await showRestSheet(context, app, rested);
    case 'note':
      await editNote(context, app, e);
    case 'remove':
      await app.workoutLog.removeExercise(e.id);
  }
}

/// The note under the Exercise name, or in grey the note from last time.
class NoteLine extends StatelessWidget {
  const NoteLine({super.key, required this.logged, required this.onTap});

  final LoggedExercise logged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text(
          logged.note ?? logged.noteHint!,
          style: AppText.bodySmall.copyWith(
            color: logged.note == null ? AppColors.placeholder : AppColors.ink,
          ),
        ),
      ),
    ),
  );
}

/// Asks for the note of a logged Exercise. The note from last time is the placeholder.
Future<void> editNote(BuildContext context, AppLayer app, LoggedExercise e) async {
  final c = TextEditingController(text: e.note);
  try {
    final note = await showShadDialog<String>(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Note'),
        actions: [
          ShadButton.outline(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ShadButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Save')),
        ],
        child: ShadInput(
          controller: c,
          autofocus: true,
          maxLines: 3,
          placeholder: Text(e.noteHint ?? 'Add a note'),
        ),
      ),
    );
    if (note != null) await app.workoutLog.setNote(e.id, note);
  } finally {
    c.dispose();
  }
}

/// Picks a rest time and saves nothing: the Routine editor saves it with the Routine.
Future<Duration?> pickRestTime(BuildContext context, String name, Duration initial) async =>
    (await showAppSheet<(Duration, bool)>(context, (_) => _RestSheet(name: name, initial: initial)))
        ?.$1;

/// Picks the rest time of an Exercise. In a past Workout ([forWorkout] false) the
/// Exercise always remembers it.
Future<void> showRestSheet(BuildContext context, AppLayer app, LoggedExercise e, {bool forWorkout = true}) async {
  final defaultRest = (await app.settings.read()).defaultRest;
  if (!context.mounted) return;
  final picked = await showAppSheet<(Duration, bool)>(
    context,
    (_) => _RestSheet(
        name: e.exercise.name, initial: e.rest ?? defaultRest, remember: forWorkout ? e.oneOffRest == null : null),
  );
  if (picked == null) return;
  final (rest, remember) = picked;
  if (forWorkout) {
    await app.workoutLog.setRest(e.id, rest, remember: remember);
  } else {
    await app.training.setRest(e.exercise.id, rest);
  }
}

class _RestSheet extends StatefulWidget {
  const _RestSheet({required this.name, required this.initial, this.remember});

  final String name;
  final Duration initial;
  /// Start of the "Use for every" switch; null hides it.
  final bool? remember;

  @override
  State<_RestSheet> createState() => _RestSheetState();
}

class _RestSheetState extends State<_RestSheet> {
  late Duration _rest = widget.initial;
  late bool _remember = widget.remember ?? true;
  late final _custom = TextEditingController(text: restOptions.contains(widget.initial) ? '' : formatMmss(widget.initial));
  String? _error;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _done() {
    if (_custom.text.trim().isNotEmpty) {
      final d = parseMmss(_custom.text);
      if (d == null) return setState(() => _error = 'Enter a time such as 1:45, above 0:00');
      _rest = d;
    }
    Navigator.pop(context, (_rest, _remember));
  }

  static String _short(Duration d) => d == Duration.zero
      ? 'Off'
      : d.inMinutes == 0
      ? '${d.inSeconds}s'
      : formatMmss(d);

  Widget _option(Duration d) => Expanded(
    child: Semantics(
      button: true,
      selected: d == _rest,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _rest = d;
          _custom.clear();
          _error = null;
        }),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: d == _rest ? AppColors.primary : AppColors.divider,
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _short(d),
              style: AppText.stat.copyWith(fontSize: 20, color: d == _rest ? AppColors.card : AppColors.ink),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rest Timer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(widget.name, style: AppText.bodySmall.copyWith(fontSize: 14)),
        ],
      ),
      for (var i = 0; i < restOptions.length; i += 4)
        Row(spacing: 8, children: [for (final d in restOptions.skip(i).take(4)) _option(d)]),
      AppField(
        key: const ValueKey('rest-custom'),
        label: 'Custom',
        controller: _custom,
        placeholder: 'm:ss',
        keyboardType: TextInputType.datetime,
      ),
      if (_error != null) Text(_error!, style: AppText.bodySmall.copyWith(color: AppColors.destructive)),
      if (widget.remember != null)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Use for every ${widget.name}', style: AppText.body),
                  const Text('Saved to the exercise for next time', style: AppText.bodySmall),
                ],
              ),
            ),
            ShadSwitch(value: _remember, onChanged: (v) => setState(() => _remember = v)),
          ],
        ),
      AppButton('Done', onPressed: _done),
    ],
  );
}

/// Picks the Exercise that takes the place of [logged]. It suggests Exercises for the same muscle;
/// a search looks in all Exercises.
class ReplaceExerciseScreen extends StatefulWidget {
  const ReplaceExerciseScreen({super.key, required this.app, required this.logged});

  final AppLayer app;
  final LoggedExercise logged;

  @override
  State<ReplaceExerciseScreen> createState() => _ReplaceExerciseState();
}

class _ReplaceExerciseState extends State<ReplaceExerciseScreen> {
  late final _muscle = widget.logged.exercise.primaryMuscles.firstOrNull;
  String _query = '';
  int? _picked;
  late Future<List<Exercise>> _list = _load();

  Future<List<Exercise>> _load() async => [
    for (final e in await widget.app.training.exercises(query: _query, muscle: _query.isEmpty ? _muscle : null))
      if (e.id != widget.logged.exercise.id) e,
  ];

  Widget _row(Exercise e, {required bool on}) => Semantics(
    button: true,
    selected: on,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _picked = e.id),
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name, style: AppText.body),
                  Text([?e.primaryMuscles.firstOrNull, ?e.equipment].map(capitalize).join(' · '),
                      style: AppText.bodySmall),
                ],
              ),
            ),
            Icon(on ? LucideIcons.circleDot : LucideIcons.circle,
                size: 22, color: on ? AppColors.primary : AppColors.placeholder),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Exercise>>(
    future: _list,
    builder: (context, snapshot) {
      final list = snapshot.data ?? const <Exercise>[];
      final picked = list.any((e) => e.id == _picked) ? _picked : list.firstOrNull?.id;
      return AppPage(
        title: 'Replace exercise',
        close: true,
        footer: AppButton(
          'Replace',
          onPressed: picked == null
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  await widget.app.workoutLog.replaceExercise(widget.logged.id, picked);
                  navigator.pop();
                },
        ),
        body: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              sliver: SliverList.list(
                children: [
                  Text.rich(
                    TextSpan(children: [
                      const TextSpan(text: 'Replacing '),
                      TextSpan(text: widget.logged.exercise.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const TextSpan(text: '. Ticked Sets are kept.'),
                    ]),
                    style: AppText.bodySmall.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  ShadInput(
                    leading: const Icon(LucideIcons.search, size: 20, color: AppColors.inkFaint),
                    placeholder: const Text('Search exercises'),
                    onChanged: (q) => setState(() {
                      _query = q.trim();
                      _list = _load();
                    }),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _query.isNotEmpty
                        ? 'Results'
                        : _muscle == null
                        ? 'All exercises'
                        : 'Same muscle',
                    style: AppText.label,
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverList.builder(
                itemCount: list.length,
                itemBuilder: (context, i) => _row(list[i], on: list[i].id == picked),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Drag the handle to move an Exercise of the Workout. A screen reader gets "Move up" and "Move down".
class ReorderExercisesScreen extends StatelessWidget {
  const ReorderExercisesScreen({super.key, required this.app, required this.workoutId});

  final AppLayer app;
  final int workoutId;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Reorder exercises',
    body: LiveQuery<Workout>(
      listenable: app,
      load: () => app.workoutLog.workout(workoutId),
      builder: (context, snapshot) {
        final list = snapshot.data?.exercises;
        if (list == null) return const AppLoading();
        void move(int from, int to) => app.workoutLog.moveExercise(list[from].id, to);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverReorderableList(
                itemCount: list.length,
                // onReorderItem gives the index after removal, which moveExercise takes.
                onReorderItem: move,
                itemBuilder: (context, i) => Semantics(
                  key: ValueKey(list[i].id),
                  customSemanticsActions: {
                    if (i > 0) const CustomSemanticsAction(label: 'Move up'): () => move(i, i - 1),
                    if (i < list.length - 1) const CustomSemanticsAction(label: 'Move down'): () => move(i, i + 1),
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.only(left: 16),
                    decoration: const BoxDecoration(
                      color: AppColors.card,
                      border: Border(bottom: BorderSide(color: AppColors.divider)),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(list[i].exercise.name, style: AppText.body)),
                        ReorderableDragStartListener(
                          index: i,
                          child: const SizedBox(
                            width: 56,
                            height: 56,
                            child: Icon(LucideIcons.gripVertical, size: 22, color: AppColors.inkMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
