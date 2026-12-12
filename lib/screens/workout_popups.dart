import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'ui.dart';

/// A popup with a round icon, a title, a text and full-width buttons below each other.
Future<T?> _ask<T>(
  BuildContext context, {
  required IconData icon,
  required Color color,
  required Color tint,
  required String title,
  required String body,
  required List<(T, String, AppButtonKind)> choices,
}) => showShadDialog<T>(
  context: context,
  builder: (context) => ShadDialog.alert(
    constraints: const BoxConstraints(maxWidth: 350),
    gap: 12,
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
          child: Icon(icon, size: 24, color: color),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
      ],
    ),
    description: Text(
      body,
      style: const TextStyle(fontSize: 15, height: 22 / 15),
    ),
    // Not in `actions`: the buttons must scroll too on a low screen with large text.
    child: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        spacing: 6,
        children: [
          for (final (value, label, kind) in choices)
            AppButton(
              label,
              kind: kind,
              onPressed: () => Navigator.pop(context, value),
            ),
        ],
      ),
    ),
  ),
);

/// Asks what to do with [count] unticked Sets: true ticks them all, false finishes without them,
/// null goes back to the Workout.
Future<bool?> askUnticked(BuildContext context, int count) => _ask<bool?>(
  context,
  icon: LucideIcons.triangleAlert,
  color: AppColors.warningDeep,
  tint: AppColors.warningTint,
  title: count == 1 ? "1 Set isn't ticked" : "$count Sets aren't ticked",
  body:
      "Unticked Sets aren't saved. Tick the ones you did, or finish without them.",
  choices: const [
    (true, 'Tick all and finish', AppButtonKind.primary),
    (false, 'Finish without them', AppButtonKind.outline),
    (null, 'Keep going', AppButtonKind.text),
  ],
);

/// Asks before the Workout in progress [w] is discarded, and says what is lost.
Future<bool> confirmDiscard(BuildContext context, Workout w) async {
  String count(int n, String one) => '$n $one${n == 1 ? '' : 's'}';
  final minutes = DateTime.now().difference(w.startedAt).inMinutes;
  final ticked = [
    for (final e in w.exercises) ...e.sets.where((s) => s.done),
  ].length;
  final ok = await _ask<bool>(
    context,
    icon: LucideIcons.trash2,
    color: AppColors.destructive,
    tint: AppColors.destructiveTint,
    title: 'Discard this workout?',
    body:
        "${count(minutes, 'minute')} and ${count(ticked, 'ticked Set')} will be lost. This can't be undone.",
    choices: const [
      (true, 'Discard workout', AppButtonKind.destructive),
      (false, 'Keep going', AppButtonKind.text),
    ],
  );
  return ok == true;
}

/// "New PR!" message at the top of the screen. It goes away by itself.
void showNewRecord(BuildContext context, NewRecord r) {
  String kg(double v) => '${v.toString().replaceAll(RegExp(r'\.0$'), '')} kg';
  final reps = r.set.reps;
  ShadToaster.of(context).show(
    ShadToast(
      alignment: Alignment.topCenter,
      offset: Offset(16, MediaQuery.paddingOf(context).top + 64),
      backgroundColor: AppColors.warningTint,
      border: ShadBorder.none,
      radius: BorderRadius.circular(AppRadius.card),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      title: Semantics(
        liveRegion: true,
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.trophy,
                size: 24,
                color: AppColors.card,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'New PR!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warningDarkInk,
                    ),
                  ),
                  Text(
                    '${r.exercise.name} · ${kg(r.set.weightKg!)}${reps == null ? '' : ' × $reps'} · beat ${kg(r.beatKg)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.warningInk,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
