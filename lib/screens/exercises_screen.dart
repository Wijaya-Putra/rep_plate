import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'custom_exercise_screen.dart';
import 'exercise_detail_screen.dart';
import 'format_home.dart' show capitalize;
import 'ui.dart';

/// Exercise library: search, filter by muscle and equipment, and add custom Exercises.
class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key, required this.app});

  final AppLayer app;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Exercises',
    actions: [
      AppIconButton(
        icon: LucideIcons.plus,
        tooltip: 'Create custom exercise',
        onPressed: () => pushScreen<void>(context, CustomExerciseScreen(app: app)),
        color: AppColors.primary,
      ),
    ],
    body: ExerciseBrowser(
      app: app,
      onTap: (e) =>
          pushScreen<void>(context, ExerciseDetailScreen(app: app, exercise: e)),
    ),
  );
}

/// Pick one or more Exercises from the library. Pops with the picked Exercises in tap order.
class ExercisePicker extends StatefulWidget {
  const ExercisePicker({super.key, required this.app});

  final AppLayer app;

  @override
  State<ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<ExercisePicker> {
  final _picked = <Exercise>[];

  Future<void> _details(Exercise e) async {
    await pushScreen<void>(context, ExerciseDetailScreen(app: widget.app, exercise: e));
    // A custom Exercise can change or go on that screen.
    final now = {for (final x in await widget.app.training.exercises()) x.id: x};
    if (!mounted) return;
    setState(() {
      final kept = [for (final p in _picked) ?now[p.id]];
      _picked
        ..clear()
        ..addAll(kept);
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = _picked.length;
    return AppPage(
      title: 'Add Exercise',
      actions: [
        ShadButton.ghost(
          onPressed: () => pushScreen<void>(context, CustomExerciseScreen(app: widget.app)),
          child: const Text(
            'Create',
            style: TextStyle(color: AppColors.primary, fontSize: 15),
          ),
        ),
      ],
      body: ExerciseBrowser(
        app: widget.app,
        selected: {for (final e in _picked) e.id},
        onInfo: _details,
        onTap: (e) => setState(() {
          if (!_picked.any((p) => p.id == e.id)) {
            _picked.add(e);
          } else {
            _picked.removeWhere((p) => p.id == e.id);
          }
        }),
      ),
      footer: AppButton(
        n == 0 ? 'Add exercises' : 'Add $n exercise${n == 1 ? '' : 's'}',
        onPressed: n == 0
            ? null
            : () => Navigator.pop(context, List<Exercise>.of(_picked)),
      ),
    );
  }
}

/// Picks one of [values] in a sheet. '' is the [none] option; null when dismissed.
Future<String?> pickLibraryValue(
  BuildContext context,
  List<String> values,
  String? current, {
  required String none,
}) => showAppSheet<String>(
  context,
  (context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
    ),
    child: SingleChildScrollView(
      child: Column(
        children: [
          for (final value in ['', ...values])
            AppTile(
              title: value.isEmpty ? none : capitalize(value),
              trailing: (current ?? '') == value
                  ? const Icon(
                      LucideIcons.check,
                      size: 18,
                      color: AppColors.primary,
                    )
                  : const SizedBox.shrink(),
              onTap: () => Navigator.pop(context, value),
            ),
        ],
      ),
    ),
  ),
);

/// Search box, equipment and muscle filter pills, and the Exercise list. With [selected] set, rows
/// show a checkbox (the picker); without it they show a chevron (the library). [onInfo] adds a
/// details button to each row.
class ExerciseBrowser extends StatefulWidget {
  const ExerciseBrowser({
    super.key,
    required this.app,
    required this.onTap,
    this.selected,
    this.onInfo,
  });

  final AppLayer app;
  final ValueChanged<Exercise> onTap;
  final Set<int>? selected;
  final ValueChanged<Exercise>? onInfo;

  @override
  State<ExerciseBrowser> createState() => _ExerciseBrowserState();
}

class _ExerciseBrowserState extends State<ExerciseBrowser> {
  String _query = '';
  String? _muscle;
  String? _equipment;
  late final _filters = Future.wait([
    widget.app.training.muscles(),
    widget.app.training.equipment(),
  ]);

  Future<void> _choose(
    String label,
    int index,
    String? current,
    ValueChanged<String?> set,
  ) async {
    final values = (await _filters)[index];
    if (!mounted) return;
    final v = await pickLibraryValue(context, values, current, none: 'All $label');
    if (v != null) set(v.isEmpty ? null : v);
  }

  Widget _pill(String all, String? value, VoidCallback onTap) {
    final on = value != null;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              height: 36,
              padding: const EdgeInsets.only(left: 14, right: 10),
              decoration: BoxDecoration(
                color: on ? AppColors.ink : AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: on ? AppColors.ink : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    on ? capitalize(value) : all,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: on ? AppColors.card : AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 16,
                    color: on ? AppColors.card : AppColors.inkMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(Exercise e, {required bool first, required bool last}) {
    final picked = widget.selected?.contains(e.id) ?? false;
    final sub = [
      ?e.primaryMuscles.firstOrNull,
      ?e.equipment,
    ].map(capitalize).join(' · ');
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTap(e),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            widget.selected == null ? 12 : 16,
            0,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border(
              top: first
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.divider),
              left: picked
                  ? const BorderSide(color: AppColors.primary, width: 4)
                  : BorderSide.none,
            ),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(first ? AppRadius.card : 0),
              bottom: Radius.circular(last ? AppRadius.card : 0),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: picked ? AppColors.selectedTint : AppColors.divider,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  e.name.isEmpty ? '' : e.name[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: picked ? AppColors.primaryDark : AppColors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.name,
                      style: AppText.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (sub.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(sub, style: AppText.bodySmall),
                      ),
                  ],
                ),
              ),
              if (widget.onInfo != null)
                Semantics(
                  container: true,
                  child: AppIconButton(
                    icon: LucideIcons.info,
                    tooltip: 'Details of ${e.name}',
                    onPressed: () => widget.onInfo!(e),
                    color: AppColors.inkMuted,
                  ),
                ),
              if (widget.selected == null)
                const Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: AppColors.inkFaint,
                )
              else
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: picked ? AppColors.primary : AppColors.card,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: picked ? AppColors.primary : AppColors.placeholder,
                      width: 2,
                    ),
                  ),
                  child: picked
                      ? const Icon(
                          LucideIcons.check,
                          size: 14,
                          color: AppColors.card,
                        )
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Column(
      children: [
        ShadInput(
          leading: const Icon(
            LucideIcons.search,
            size: 20,
            color: AppColors.inkFaint,
          ),
          placeholder: const Text('Search exercises'),
          decoration: const ShadDecoration(
            color: AppColors.divider,
            border: ShadBorder.none,
          ),
          onChanged: (q) => setState(() => _query = q),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _pill(
                'All equipment',
                _equipment,
                () => _choose(
                  'equipment',
                  1,
                  _equipment,
                  (v) => setState(() => _equipment = v),
                ),
              ),
              const SizedBox(width: 6),
              _pill(
                'All muscles',
                _muscle,
                () => _choose(
                  'muscles',
                  0,
                  _muscle,
                  (v) => setState(() => _muscle = v),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.app,
            builder: (context, _) => FutureBuilder<List<Exercise>>(
              future: widget.app.training.exercises(
                query: _query,
                muscle: _muscle,
                equipment: _equipment,
              ),
              builder: (context, snapshot) {
                final list = snapshot.data;
                if (list == null) return const AppLoading();
                final browse = widget.selected == null;
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: list.length + (browse ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == list.length) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text(
                          'Exercises and images: free-exercise-db by yuhonas '
                          '(github.com/yuhonas/free-exercise-db), public domain (Unlicense).',
                          style: AppText.caption,
                        ),
                      );
                    }
                    return _row(
                      list[i],
                      first: i == 0,
                      last: i == list.length - 1,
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
