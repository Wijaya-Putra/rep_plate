import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';

/// Rename, add, remove and reorder Meal Slots.
class MealSlotsScreen extends StatelessWidget {
  const MealSlotsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _add(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(title: 'Add Meal Slot'),
    );
    if (name != null) await app.foodLog.addMealSlot(name);
  }

  Future<void> _rename(BuildContext context, MealSlot slot) async {
    final name = await showDialog<String>(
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
      moveTo = await showDialog<int>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text('Move the entries of ${slot.name} to'),
          children: [
            for (final s in slots)
              if (s.id != slot.id)
                SimpleDialogOption(onPressed: () => Navigator.pop(context, s.id), child: Text(s.name)),
          ],
        ),
      );
      if (moveTo == null) return;
    }
    await app.foodLog.removeMealSlot(slot.id, moveTo: moveTo);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Meal Slots')),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Add Meal Slot',
      onPressed: () => _add(context),
      child: const Icon(Icons.add),
    ),
    body: ListenableBuilder(
      listenable: app,
      builder: (context, _) => FutureBuilder(
        future: app.foodLog.mealSlots(),
        builder: (context, snapshot) {
          final slots = snapshot.data;
          if (slots == null) return const SizedBox.shrink();
          return ReorderableListView(
            padding: const EdgeInsets.only(bottom: 88),
            onReorderItem: (from, to) {
              final ids = [for (final s in slots) s.id];
              final moved = ids.removeAt(from);
              ids.insert(to, moved);
              app.foodLog.reorderMealSlots(ids);
            },
            children: [
              for (final s in slots)
                ListTile(
                  key: ValueKey(s.id),
                  title: Text(s.name),
                  onTap: () => _rename(context, s),
                  trailing: slots.length > 1
                      ? IconButton(
                          icon: const Icon(Icons.delete),
                          tooltip: 'Remove ${s.name}',
                          onPressed: () => _remove(context, s, slots),
                        )
                      : null,
                ),
            ],
          );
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
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _name,
      autofocus: true,
      decoration: const InputDecoration(labelText: 'Name'),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _done, child: const Text('Save')),
    ],
  );
}
