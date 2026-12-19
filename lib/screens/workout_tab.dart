import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'exercises_screen.dart';
import 'history_screens.dart';
import 'routines_screen.dart';
import 'ui.dart';
import 'workout_screen.dart';

void _push(BuildContext context, Widget screen) =>
    pushScreen<void>(context, screen);

/// Resumes the Workout in progress, or starts one (from a Routine if [routineId] is set), then opens it.
Future<void> _start(
  BuildContext context,
  AppLayer app, {
  int? routineId,
}) async {
  final active = await app.workoutLog.activeWorkout();
  final id =
      active?.id ?? await app.workoutLog.startWorkout(routineId: routineId);
  if (context.mounted) _push(context, WorkoutScreen(app: app, workoutId: id));
}

/// A white 48 px button (Start Empty Workout, New Routine, Exercises).
class _WhiteButton extends StatelessWidget {
  const _WhiteButton(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(icon, size: 20, color: AppColors.ink),
            fitLabel(
              Text(
                label,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Start a Workout, or open a Routine.
class WorkoutTab extends StatefulWidget {
  const WorkoutTab({super.key, required this.app});

  final AppLayer app;

  @override
  State<WorkoutTab> createState() => _WorkoutTabState();
}

class _WorkoutTabState extends State<WorkoutTab> {
  AppLayer get app => widget.app;
  bool _history = false;

  Future<void> _create(BuildContext context) => createRoutine(context, app);

  Widget _empty(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
    child: Column(
      spacing: 8,
      children: [
        Container(
          width: 56,
          height: 56,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            LucideIcons.dumbbell,
            size: 28,
            color: AppColors.primary,
          ),
        ),
        const Text(
          'No Routines yet',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        Text(
          'A Routine is a saved list of exercises, like Push day. Start one with a single tap next time.',
          textAlign: TextAlign.center,
          style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14),
        ),
        const SizedBox(height: 8),
        AppButton(
          'Create your first Routine',
          icon: LucideIcons.plus,
          onPressed: () => _create(context),
        ),
        AppButton(
          'Browse exercises',
          kind: AppButtonKind.outline,
          onPressed: () => _push(context, ExercisesScreen(app: app)),
        ),
      ],
    ),
  );

  Widget _card(BuildContext context, Routine r) => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Transform.translate(
          offset: const Offset(10, 0),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _push(
                    context,
                    RoutineDetailScreen(app: app, routineId: r.id),
                  ),
                  child: SizedBox(
                    height: 44,
                    child: Row(
                      spacing: 10,
                      children: [
                        AppIconChip(r.icon.icon),
                        Expanded(
                          child: Text(
                            r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AppIconButton(
                icon: LucideIcons.ellipsis,
                tooltip: '${r.name} options',
                onPressed: () => showRoutineOptions(context, app, r),
              ),
            ],
          ),
        ),
        Text(
          r.exercises.map((e) => e.exercise.name).join(', '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.bodySmall.copyWith(height: 18 / 13),
        ),
        const SizedBox(height: 12),
        ShadButton(
          height: 44,
          onPressed: () => _start(context, app, routineId: r.id),
          child: const Text('Start Routine'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.page,
    child: Column(
      children: [
        ColoredBox(
          color: AppColors.card,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  height: 56,
                  padding: const EdgeInsets.only(left: 16, right: 6),
                  alignment: Alignment.centerLeft,
                  child: const Text('Workout', style: AppText.pageTitle),
                ),
                AppUnderlineTabs<bool>(
                  value: _history,
                  options: const [(false, 'Routines'), (true, 'History')],
                  onChanged: (v) => setState(() => _history = v),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _history ? WorkoutHistoryList(app: app) : _routines(context),
        ),
      ],
    ),
  );

  Widget _routines(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder<List<Routine>>(
        future: app.routines.all(),
        builder: (context, snapshot) {
          final routines = snapshot.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              _WhiteButton(
                'Start Empty Workout',
                LucideIcons.plus,
                () => _start(context, app),
              ),
              const SizedBox(height: 12),
              if (routines == null)
                const AppLoading()
              else if (routines.isEmpty)
                _empty(context)
              else ...[
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: _WhiteButton(
                        'New Routine',
                        LucideIcons.plus,
                        () => _create(context),
                      ),
                    ),
                    Expanded(
                      child: _WhiteButton(
                        'Exercises',
                        LucideIcons.dumbbell,
                        () => _push(context, ExercisesScreen(app: app)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('My Routines (${routines.length})', style: AppText.label),
                const SizedBox(height: 12),
                for (final r in routines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _card(context, r),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

String _thousands(num v) {
  final s = v.round().toString();
  return s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
}

/// One Routine: Exercises, Sets and planned volume, each Exercise's target Sets, with Start and Edit.
class RoutineDetailScreen extends StatelessWidget {
  const RoutineDetailScreen({
    super.key,
    required this.app,
    required this.routineId,
  });

  final AppLayer app;
  final int routineId;

  Widget _stat(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppText.stat.copyWith(fontSize: 24, height: 26 / 24),
        ),
      ],
    ),
  );

  Future<void> _options(BuildContext context, Routine r, int i) async {
    final e = r.exercises[i];
    final choice = await pickOne<String>(context, e.exercise.name, [
      if (i > 0) ('up', 'Move up'),
      if (i < r.exercises.length - 1) ('down', 'Move down'),
      ('remove', 'Remove Exercise'),
    ]);
    switch (choice) {
      case 'up':
        await app.routines.moveExercise(e.id, i - 1);
      case 'down':
        await app.routines.moveExercise(e.id, i + 1);
      case 'remove':
        await app.routines.removeExercise(e.id);
    }
  }

  Widget _exercise(BuildContext context, Routine r, int i) {
    final e = r.exercises[i];
    final t = e.exercise.type;
    // Each target Set shows the fields of the Exercise Type.
    final heads = [
      'SET',
      if (t.hasWeight) 'KG',
      if (t.hasReps) 'REPS',
      if (t.hasDuration) 'MIN',
      if (t.hasDistance) 'KM',
    ];
    Widget grid(
      List<String> cells, {
      required double height,
      required TextStyle style,
      bool rule = false,
    }) => Container(
      height: height,
      decoration: BoxDecoration(
        border: rule
            ? const Border(top: BorderSide(color: AppColors.divider))
            : null,
      ),
      child: Row(
        children: [
          for (final (n, c) in cells.indexed)
            n == 0
                ? SizedBox(
                    width: 40,
                    child: Text(
                      c,
                      style: n == 0 && rule
                          ? style.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkMuted,
                            )
                          : style,
                    ),
                  )
                : Expanded(child: Text(c, style: style)),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(10, -6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    e.exercise.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                AppIconButton(
                  icon: LucideIcons.ellipsis,
                  tooltip: '${e.exercise.name} options',
                  onPressed: () => _options(context, r, i),
                ),
              ],
            ),
          ),
          grid(
            heads,
            height: 24,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.inkMuted,
            ),
          ),
          for (final (n, s) in e.sets.indexed)
            grid(
              [
                '${n + 1}',
                if (t.hasWeight)
                  s.weightKg == null ? '-' : '${plainNumber(s.weightKg)} kg',
                if (t.hasReps) s.reps == null ? '-' : '${s.reps} reps',
                if (t.hasDuration)
                  s.durationSeconds == null
                      ? '-'
                      : '${plainNumber(s.durationSeconds! / 60)} min',
                if (t.hasDistance)
                  s.distanceKm == null
                      ? '-'
                      : '${plainNumber(s.distanceKm)} km',
              ],
              height: 34,
              style: const TextStyle(fontSize: 14),
              rule: true,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) => FutureBuilder<Routine>(
      future: app.routines.routine(routineId),
      builder: (context, snapshot) {
        final r = snapshot.data;
        if (r == null) {
          return const AppLoading();
        }
        final sets = [for (final e in r.exercises) ...e.sets];
        final volume = sets
            .where((s) => s.type != SetType.warmUp)
            .fold(0.0, (t, s) => t + (s.weightKg ?? 0) * (s.reps ?? 0));
        return AppPage(
          title: r.name,
          actions: [
            ShadButton.ghost(
              onPressed: () =>
                  _push(context, RoutineScreen(app: app, routineId: r.id)),
              child: const Text(
                'Edit',
                style: TextStyle(color: AppColors.primary, fontSize: 15),
              ),
            ),
          ],
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                spacing: 12,
                children: [
                  _stat('Exercises', '${r.exercises.length}'),
                  _stat('Sets', '${sets.length}'),
                  _stat('Planned volume', '${_thousands(volume)} kg'),
                ],
              ),
              const SizedBox(height: 12),
              ShadButton(
                height: 48,
                width: double.infinity,
                onPressed: () => _start(context, app, routineId: r.id),
                child: const Text('Start Routine'),
              ),
              for (final i in List.generate(r.exercises.length, (i) => i))
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _exercise(context, r, i),
                ),
            ],
          ),
        );
      },
    ),
  );
}
