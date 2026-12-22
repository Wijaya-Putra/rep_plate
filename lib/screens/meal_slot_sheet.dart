import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'meal_slots_screen.dart';
import 'sheets.dart';
import 'ui.dart';

/// Asks for the Meal Slot to add to, with the calories logged on [day] in each one; null when dismissed.
/// [pickedAt] is the time that chose [selected]; null when the user chose it.
Future<int?> pickMealSlot(BuildContext context, AppLayer app,
    {required DateTime day, required int selected, DateTime? pickedAt}) async {
  final slots = await app.foodLog.mealSlots();
  final entries = await app.foodLog.entries(day);
  String logged(MealSlot s) {
    final own = entries.where((e) => e.slotId == s.id);
    if (own.isEmpty) return 'Nothing yet';
    return '${formatAmount(own.fold(0.0, (t, e) => t + (e.amount(Nutrient.energyKcal) ?? 0)))} kcal logged';
  }

  if (!context.mounted) return null;
  return showAppSheet<int>(
    context,
    (sheet) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Add to which Meal Slot?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      for (final (i, s) in slots.indexed) ...[
        if (i > 0) const ColoredBox(color: AppColors.divider, child: SizedBox(height: 1)),
        SheetOptionRow(
          value: s.id,
          label: s.name,
          subtitle: s.id == selected && pickedAt != null
              ? "${logged(s)} · picked because it's ${formatTime(pickedAt)}"
              : logged(s),
          selected: s.id == selected,
          onTap: () => Navigator.pop(sheet, s.id),
        ),
      ],
      const SizedBox(height: 6),
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.pop(sheet);
            pushScreen<void>(context, MealSlotsScreen(app: app));
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: Text('Edit Meal Slots', style: AppText.cardTitle.copyWith(color: AppColors.primary)),
            ),
          ),
        ),
      ),
    ]),
  );
}
