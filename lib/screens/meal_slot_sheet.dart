import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
import 'meal_slots_screen.dart';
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
    (sheet) => Flexible(
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Add to which Meal Slot?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final (i, s) in slots.indexed)
            Semantics(
              button: true,
              inMutuallyExclusiveGroup: true,
              checked: s.id == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(sheet, s.id),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration:
                      BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.divider))),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.name, style: AppText.body.copyWith(fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(
                            s.id == selected && pickedAt != null
                                ? "${logged(s)} · picked because it's ${formatTime(pickedAt)}"
                                : logged(s),
                            style: AppText.bodySmall),
                      ]),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 22,
                      height: 22,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 2, color: s.id == selected ? AppColors.primary : AppColors.placeholder)),
                      child: s.id == selected
                          ? const DecoratedBox(decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))
                          : null,
                    ),
                  ]),
                ),
              ),
            ),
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
      ),
    ),
  );
}
