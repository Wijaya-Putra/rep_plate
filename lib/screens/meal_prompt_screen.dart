import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'food_log_screen.dart';
import 'prompt_steps.dart';
import 'ui.dart';

/// Copy the meal-photo AI Prompt, paste the reply, check the items, save them as Low accuracy entries.
/// Saves on [day] (default today) into the Meal Slot [slot] (default from the time of day).
class MealPromptScreen extends StatefulWidget {
  const MealPromptScreen({super.key, required this.app, this.day, this.slot, this.now});

  final AppLayer app;
  final DateTime? day;
  final int? slot;

  /// Test hook for "now".
  final DateTime? now;

  @override
  State<MealPromptScreen> createState() => _MealPromptScreenState();
}

class _MealPromptScreenState extends State<MealPromptScreen> {
  final _reply = TextEditingController();
  List<String> _errors = [];
  List<MealItem> _items = [];
  List<MealSlot> _slots = [];
  late final DateTime _now = widget.now ?? DateTime.now();
  late int? _slot = widget.slot;

  @override
  void initState() {
    super.initState();
    widget.app.foodLog.mealSlots().then((s) {
      if (mounted) setState(() => (_slots = s, _slot ??= defaultSlotFor(_now, s)));
    });
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _check() => setState(() {
        final r = widget.app.mealPrompt.parse(_reply.text);
        _errors = r.errors;
        _items = r.items;
      });

  Future<void> _save() async {
    final slot = _slot ?? defaultSlotFor(_now, await widget.app.foodLog.mealSlots());
    final d = widget.day ?? _now;
    await widget.app.mealPrompt.save(_items, at: DateTime(d.year, d.month, d.day, _now.hour, _now.minute), slot: slot);
    if (mounted) Navigator.of(context).pop();
  }

  String get _slotName => _slots.where((s) => s.id == _slot).firstOrNull?.name ?? '';

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Meal photo',
      footer: _items.isEmpty ? null : AppButton('Save entry', onPressed: _save),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PromptCard(
          prompt: widget.app.mealPrompt.text,
          askText: 'Paste the prompt and your meal photo into your AI app.',
          reply: _reply,
          onCheck: _check,
        ),
        for (final e in _errors) Padding(padding: const EdgeInsets.only(top: 8), child: Text(e, style: const TextStyle(color: AppColors.destructive))),
        if (_items.isNotEmpty) ...[
          const SizedBox(height: 16),
          const AppSectionLabel('Found in the reply'),
          const SizedBox(height: 8),
          AppGroup(children: [
            for (final i in _items)
              AppTile(
                title: i.name,
                subtitle: '${formatAmount(i.grams)} g · $_slotName',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.warningTint, borderRadius: BorderRadius.circular(999)),
                  child: Text('Low accuracy', style: AppText.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.warningInk)),
                ),
              ),
          ]),
        ],
      ]),
    );
  }
}
