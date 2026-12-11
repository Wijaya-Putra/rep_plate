import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../design.dart';
import 'food_form_screen.dart';
import 'prompt_steps.dart';
import 'ui.dart';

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
    final food = await pushScreen<Food>(context, FoodFormScreen(app: widget.app, draft: draft));
    if (food != null && mounted) Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Label photo',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PromptCard(
          prompt: labelPrompt,
          askText: 'Paste the prompt and a photo of the label into your AI app.',
          reply: _reply,
          onCheck: _check,
        ),
        if (_errors.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('The reply is not valid. Nothing was saved.', style: const TextStyle(color: AppColors.destructive)),
          for (final e in _errors) Text('• $e', style: AppText.bodySmall),
        ],
      ]),
    );
  }
}
