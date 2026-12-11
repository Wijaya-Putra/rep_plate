import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_layer.dart';
import 'food_form_screen.dart';

/// Copy the label-photo AI Prompt, paste the reply, see it checked, then edit and save. Pops with the new Food.
class LabelPromptScreen extends StatefulWidget {
  const LabelPromptScreen({super.key, required this.app});

  final AppLayer app;

  @override
  State<LabelPromptScreen> createState() => _LabelPromptScreenState();
}

class _LabelPromptScreenState extends State<LabelPromptScreen> {
  final _reply = TextEditingController();
  List<String> _errors = [];

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final r = parseLabelReply(_reply.text);
    if (r.food == null) return setState(() => _errors = r.errors);
    setState(() => _errors = []);
    final draft = Food(0, r.food!.name, FoodSource.label, r.food!.per100g);
    final food = await Navigator.of(context)
        .push<Food>(MaterialPageRoute(builder: (_) => FoodFormScreen(app: widget.app, draft: draft)));
    if (food != null && mounted) Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Label photo')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('1. Copy the prompt. 2. Paste it into your AI chat with a photo of the label. '
            '3. Paste the reply here.'),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.copy),
          label: const Text('Copy prompt'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: labelPrompt));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copied')));
            }
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _reply,
          maxLines: 8,
          decoration: const InputDecoration(labelText: 'AI reply', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        FilledButton(onPressed: _check, child: const Text('Check reply')),
        if (_errors.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('The reply is not valid. Nothing was saved.',
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
          for (final e in _errors) Text('• $e'),
        ],
      ]),
    );
  }
}
