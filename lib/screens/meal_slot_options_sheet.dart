import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'alert_popup.dart' show countOf;
import 'copy_meal_sheet.dart';
import 'saved_meals_screen.dart';
import 'ui.dart';

enum _Option { skip, undoSkip, save, copy }

/// The actions of the Meal Slot [slot] on [day]: skip it when it is empty, save its Foods as a Saved Meal, or copy a meal into it.
/// [canCopy] tells if the last days have a meal to copy.
Future<void> showMealSlotOptions(BuildContext context, AppLayer app,
    {required DateTime day, required MealSlot slot, required DateTime today, required bool canCopy}) async {
  final items = await app.savedMeals.itemsLoggedOn(day, slot: slot.id);
  final entries = (await app.foodLog.entries(day)).where((e) => e.slotId == slot.id);
  final skipped = (await app.foodLog.skippedOn(day)).contains(slot.id);
  if (!context.mounted) return;
  final leftOut = [
    if (entries.any((e) => e.isQuickAdd)) 'Quick Adds',
    if (entries.any((e) => !e.isQuickAdd && e.foodId == null)) 'deleted foods',
  ].join(' and ');
  final choice = await showAppSheet<_Option>(
    context,
    (sheet) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(slot.name, style: AppText.sectionTitle),
      const SizedBox(height: 2),
      Text(dayLabel(day), style: AppText.bodySmall),
      const SizedBox(height: 8),
      if (skipped)
        _OptionRow(
          icon: LucideIcons.undo2,
          title: 'Undo skip',
          subtitle: '${slot.name} is marked as skipped',
          onTap: () => Navigator.pop(sheet, _Option.undoSkip),
        )
      else
        _OptionRow(
          icon: LucideIcons.x,
          title: 'Skip ${slot.name}',
          subtitle: entries.isEmpty ? 'Counts as skipped, not as forgotten' : 'Only an empty Meal Slot can be skipped',
          onTap: entries.isEmpty ? () => Navigator.pop(sheet, _Option.skip) : null,
        ),
      const ColoredBox(color: AppColors.divider, child: SizedBox(height: 1)),
      _OptionRow(
        icon: LucideIcons.bookmark,
        title: 'Save as Saved Meal',
        subtitle: items.isEmpty
            ? 'Needs at least one food in ${slot.name}'
            : '${countOf(items.length, 'food', 'foods')}${leftOut.isEmpty ? '' : ' · ${capitalize(leftOut)} are left out'}',
        onTap: items.isEmpty ? null : () => Navigator.pop(sheet, _Option.save),
      ),
      const ColoredBox(color: AppColors.divider, child: SizedBox(height: 1)),
      _OptionRow(
        icon: LucideIcons.copy,
        title: 'Copy a meal into ${slot.name}',
        subtitle: canCopy ? 'From another day' : 'No food in the last 30 days',
        onTap: canCopy ? () => Navigator.pop(sheet, _Option.copy) : null,
      ),
      const SizedBox(height: 8),
      const Text('Adding a food to a skipped Meal Slot clears the skip.', style: AppText.bodySmall),
    ]),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _Option.skip:
      await app.foodLog.skip(day, slot.id);
    case _Option.undoSkip:
      await app.foodLog.undoSkip(day, slot.id);
    case _Option.save:
      final name = await openSavedMealForm(context, app, null, items: items);
      if (name != null && context.mounted) showToast(context, 'Saved $name');
    case _Option.copy:
      await showCopyMeal(context, app, day: day, slot: slot.id, today: today);
  }
}

/// A 58 px row with a plain icon. Without [onTap] it is disabled.
class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            SizedBox(width: 32, child: Icon(icon, size: 20, color: on ? AppColors.inkMuted : AppColors.placeholder)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.body.copyWith(color: on ? AppColors.ink : AppColors.placeholder)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.bodySmall),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
