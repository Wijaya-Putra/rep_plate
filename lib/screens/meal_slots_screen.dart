import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'alert_popup.dart';
import 'sheets.dart';
import 'ui.dart';

/// Rename, add, remove and reorder Meal Slots.
class MealSlotsScreen extends StatelessWidget {
  const MealSlotsScreen({super.key, required this.app});

  final AppLayer app;

  /// Two Meal Slots with one name look the same in every picker. [own] is the one that gets the name.
  String? Function(String) _unique(List<MealSlot> slots, [MealSlot? own]) => (text) {
        final name = text.trim().toLowerCase();
        return slots.any((s) => s.id != own?.id && s.name.trim().toLowerCase() == name)
            ? 'You already have a Meal Slot with this name.'
            : null;
      };

  Future<void> _add(BuildContext context, List<MealSlot> slots) async {
    final name = await showInputSheet(context, title: 'Add Meal Slot', label: 'Name', validator: _unique(slots));
    if (name != null) await app.foodLog.addMealSlot(name);
  }

  Future<void> _rename(BuildContext context, MealSlot slot, List<MealSlot> slots) async {
    final name = await showInputSheet(context,
        title: 'Rename Meal Slot', label: 'Name', initial: slot.name, validator: _unique(slots, slot));
    if (name != null) await app.foodLog.renameMealSlot(slot.id, name);
  }

  Future<void> _remove(BuildContext context, MealSlot slot, List<MealSlot> slots) async {
    final count = await app.foodLog.entryCount(slot.id);
    if (!context.mounted) return;
    final i = slots.indexWhere((s) => s.id == slot.id);
    final choice = await confirmRemoveSlot(context, slot, count,
        others: [for (final s in slots) if (s.id != slot.id) s], initial: slots[i == 0 ? 1 : i - 1].id);
    if (choice != null) await app.foodLog.removeMealSlot(slot.id, moveTo: choice.moveTo);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Meal Slots',
    body: ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder(
        future: app.foodLog.mealSlots(),
        builder: (context, snapshot) {
          final slots = snapshot.data;
          if (slots == null) return const SizedBox.shrink();
          return ListView(padding: const EdgeInsets.all(16), children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: ColoredBox(
                color: AppColors.card,
                child: ReorderableList(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: slots.length,
                  onReorderItem: (from, to) {
                    final ids = [for (final s in slots) s.id];
                    final moved = ids.removeAt(from);
                    ids.insert(to, moved);
                    app.foodLog.reorderMealSlots(ids);
                  },
                  itemBuilder: (context, i) {
                    final s = slots[i];
                    return Container(
                      key: ValueKey(s.id),
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.only(left: 6, right: 4),
                      decoration: BoxDecoration(
                          color: AppColors.card,
                          border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.divider))),
                      child: Row(children: [
                        ReorderableDragStartListener(
                          index: i,
                          child: Semantics(
                            label: 'Drag to reorder ${s.name}',
                            child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(LucideIcons.gripVertical, size: 22, color: AppColors.inkFaint)),
                          ),
                        ),
                        Expanded(child: Text(s.name, style: AppText.body)),
                        AppIconButton(icon: LucideIcons.pencil, tooltip: 'Rename ${s.name}', onPressed: () => _rename(context, s, slots)),
                        slots.length > 1
                            ? AppIconButton(
                                icon: LucideIcons.trash2,
                                tooltip: 'Remove ${s.name}',
                                onPressed: () => _remove(context, s, slots))
                            : const SizedBox(width: 44),
                      ]),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppButton('Add Meal Slot', kind: AppButtonKind.tint, icon: LucideIcons.plus, onPressed: () => _add(context, slots)),
            const SizedBox(height: 12),
            const Text('Drag the handle to reorder. Removing a slot asks where its entries should move.',
                style: TextStyle(fontSize: 13, height: 18 / 13, color: AppColors.inkMuted)),
          ]);
        },
      ),
    ),
  );
}

/// Asks before a Meal Slot goes and, when it has entries, where they move. Null when cancelled.
Future<({int? moveTo})?> confirmRemoveSlot(BuildContext context, MealSlot slot, int count,
    {required List<MealSlot> others, required int initial}) async {
  int? moveTo = count == 0 ? null : initial;
  final ok = await showAlertPopup(
    context,
    icon: popupTrash,
    title: 'Remove ${slot.name}?',
    body: count == 0
        ? '${slot.name} has no food entries.'
        : '${slot.name} has ${countOf(count, 'food entry. Move it', 'food entries. Move them')} to:',
    extra: count == 0
        ? null
        : StatefulBuilder(
            builder: (context, setState) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final s in others)
                SheetOptionRow(
                  value: s.id,
                  label: s.name,
                  selected: s.id == moveTo,
                  onTap: () => setState(() => moveTo = s.id),
                ),
            ]),
          ),
    confirm: count == 0 ? 'Remove' : 'Remove and move entries',
    destructive: true,
  );
  return ok ? (moveTo: moveTo) : null;
}
