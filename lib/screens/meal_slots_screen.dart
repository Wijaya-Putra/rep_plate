import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'alert_popup.dart';
import 'ui.dart';

/// Rename, add, remove and reorder Meal Slots.
class MealSlotsScreen extends StatelessWidget {
  const MealSlotsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _add(BuildContext context) async {
    final name = await showShadDialog<String>(
      context: context,
      builder: (_) => const MealSlotNameDialog(title: 'Add Meal Slot'),
    );
    if (name != null) await app.foodLog.addMealSlot(name);
  }

  Future<void> _rename(BuildContext context, MealSlot slot) async {
    final name = await showShadDialog<String>(
      context: context,
      builder: (_) => MealSlotNameDialog(title: 'Rename Meal Slot', initial: slot.name),
    );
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
                        AppIconButton(icon: LucideIcons.pencil, tooltip: 'Rename ${s.name}', onPressed: () => _rename(context, s)),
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
            AppButton('Add Meal Slot', kind: AppButtonKind.tint, icon: LucideIcons.plus, onPressed: () => _add(context)),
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
        : ShadRadioGroup<int>(
            initialValue: initial,
            onChanged: (v) => moveTo = v,
            spacing: 0,
            items: [
              for (final s in others)
                ShadRadio(
                  value: s.id,
                  size: 22,
                  circleSize: 12,
                  radioPadding: EdgeInsets.zero,
                  padding: const EdgeInsets.only(left: 12),
                  label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13), child: Text(s.name, style: AppText.input)),
                ),
            ],
          ),
    confirm: count == 0 ? 'Remove' : 'Remove and move entries',
    destructive: true,
  );
  return ok ? (moveTo: moveTo) : null;
}

/// Asks for one line of text. Owns its controller, so the dialog exit animation never uses a disposed one.
class MealSlotNameDialog extends StatefulWidget {
  const MealSlotNameDialog({super.key, required this.title, this.initial, this.label = 'Name', this.keyboardType});

  final String title;
  final String? initial;
  final String label;
  final TextInputType? keyboardType;

  @override
  State<MealSlotNameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<MealSlotNameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) => ShadDialog(
    title: Text(widget.title),
    closeIcon: const SizedBox.shrink(),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label, style: AppText.label),
      const SizedBox(height: 6),
      ShadInput(controller: _name, keyboardType: widget.keyboardType, autofocus: true, onSubmitted: (_) => _done()),
      const SizedBox(height: 14),
      Row(spacing: 10, children: [
        Expanded(
          child: ShadButton.outline(
              height: 48, onPressed: () => Navigator.pop(context), child: fitLabel(const Text('Cancel'))),
        ),
        Expanded(child: ShadButton(height: 48, onPressed: _done, child: fitLabel(const Text('Save')))),
      ]),
    ]),
  );
}
