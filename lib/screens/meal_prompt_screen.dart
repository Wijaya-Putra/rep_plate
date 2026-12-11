import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import 'ui.dart';

/// Copy the meal-photo AI Prompt, paste the reply, edit the items, save them.
class MealPromptScreen extends StatefulWidget {
  const MealPromptScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<MealPromptScreen> createState() => _MealPromptScreenState();
}

class _MealPromptScreenState extends State<MealPromptScreen> {
  final _reply = TextEditingController();
  List<String> _errors = [];
  List<(TextEditingController, TextEditingController, Nutrients)> _items = [];

  void _check() => setState(() {
        final r = widget.app.mealPrompt.parse(_reply.text);
        _errors = r.errors;
        _items = [
          for (final i in r.items)
            (TextEditingController(text: i.name), TextEditingController(text: formatAmount(i.grams)), i.per100g),
        ];
      });

  Future<void> _save() async {
    final items = <MealItem>[];
    for (final (name, grams, per100g) in _items) {
      final g = double.tryParse(grams.text.trim().replaceAll(',', '.'));
      if (name.text.trim().isEmpty || g == null || g < 0) {
        setState(() => _errors = ['Each item needs a name and a grams value of 0 or more']);
        return;
      }
      items.add(MealItem(name.text.trim(), g, per100g));
    }
    final slot = (await widget.app.foodLog.mealSlots()).first.id;
    await widget.app.mealPrompt.save(items, at: DateTime.now(), slot: slot);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final destructive = ShadTheme.of(context).colorScheme.destructive;
    return AppPage(
      title: 'Meal photo AI Prompt',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ShadButton.outline(
          leading: const Icon(LucideIcons.copy),
          child: const Text('Copy prompt'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: widget.app.mealPrompt.text));
            if (context.mounted) showToast(context, 'Prompt copied');
          },
        ),
        const SizedBox(height: 16),
        const Text('Paste the AI reply'),
        const SizedBox(height: 4),
        ShadTextarea(controller: _reply, minHeight: 120),
        ShadButton(onPressed: _check, child: const Text('Check reply')),
        for (final e in _errors) Text(e, style: TextStyle(color: destructive)),
        for (final (name, grams, _) in _items) ...[
          ShadInput(controller: name, placeholder: const Text('Food')),
          ShadInput(
            controller: grams,
            placeholder: const Text('Grams'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
        if (_items.isNotEmpty) ShadButton(onPressed: _save, child: const Text('Save as Low accuracy entries')),
      ]),
    );
  }
}
