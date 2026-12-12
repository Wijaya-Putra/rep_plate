import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'ui.dart';

/// Rename, add, remove and reorder Meal Slots.
class MealSlotsScreen extends StatelessWidget {
  const MealSlotsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _add(BuildContext context) async {
    final name = await showShadDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(title: 'Add Meal Slot'),
    );
    if (name != null) await app.foodLog.addMealSlot(name);
  }

  Future<void> _rename(BuildContext context, MealSlot slot) async {
    final name = await showShadDialog<String>(
      context: context,
      builder: (_) => _NameDialog(title: 'Rename Meal Slot', initial: slot.name),
    );
    if (name != null) await app.foodLog.renameMealSlot(slot.id, name);
  }

  /// Asks where to move the entries first when the slot has any.
  Future<void> _remove(BuildContext context, MealSlot slot, List<MealSlot> slots) async {
    int? moveTo;
    if (await app.foodLog.hasEntries(slot.id)) {
      if (!context.mounted) return;
      moveTo = await showShadDialog<int>(
        context: context,
        builder: (context) => ShadDialog(
          title: Text('Move the entries of ${slot.name} to'),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final s in slots)
              if (s.id != slot.id)
                ShadButton.ghost(onPressed: () => Navigator.pop(context, s.id), child: Text(s.name)),
          ]),
        ),
      );
      if (moveTo == null) return;
    }
    await app.foodLog.removeMealSlot(slot.id, moveTo: moveTo);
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

/// Owns its controller, so the dialog exit animation never uses a disposed one.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, this.initial});

  final String title;
  final String? initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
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
    actions: [
      ShadButton.outline(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ShadButton(onPressed: _done, child: const Text('Save')),
    ],
    child: ShadInput(
      controller: _name,
      autofocus: true,
      placeholder: const Text('Name'),
      onSubmitted: (_) => _done(),
    ),
  );
}
