import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../design.dart';
import 'meal_review_screen.dart';
import 'prompt_steps.dart';
import 'ui.dart';

/// Copy the meal-photo AI Prompt and paste the reply. A valid reply opens [MealReviewScreen].
/// Saves on [day] (default today) into the Meal Slot [slot] (default from the time of day).
/// Pops with true after a save.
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
  bool _unreadable = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final r = widget.app.mealPrompt.parse(_reply.text);
    setState(() => _unreadable = r.errors.isNotEmpty);
    if (_unreadable) return;
    final saved = await pushScreen<bool>(context,
        MealReviewScreen(app: widget.app, items: r.items, day: widget.day, slot: widget.slot, now: widget.now));
    if (saved == true && mounted) Navigator.of(context).pop(true);
  }

  List<Widget> _error() {
    final border = ShadBorder.all(color: AppColors.destructive, width: 2, radius: BorderRadius.circular(AppRadius.input));
    return [
      const Text('AI reply', style: AppText.label),
      const SizedBox(height: 6),
      ShadTextarea(
          controller: _reply, minHeight: 120, decoration: ShadDecoration(border: border, focusedBorder: border)),
      const SizedBox(height: 12),
      Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: AppColors.destructiveFaint, borderRadius: BorderRadius.circular(12)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.destructive),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                const TextSpan(children: [
                  TextSpan(text: 'No foods found in this reply.', style: TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(
                      text: ' The AI didn\'t answer in the prompt\'s format. Ask it to '
                          '"answer using the format in my prompt", then paste the new reply.'),
                ]),
                style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14, color: AppColors.destructiveInk),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      CopyPromptButton(widget.app.mealPrompt.text, label: 'Copy prompt again'),
      const SizedBox(height: 12),
      AppButton('Check reply', kind: AppButtonKind.outline, small: true, onPressed: _check),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Meal photo',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (_unreadable)
          ..._error()
        else
          PromptCard(
            prompt: widget.app.mealPrompt.text,
            askText: 'Paste the prompt and your meal photo into your AI app.',
            reply: _reply,
            onCheck: _check,
          ),
      ]),
    );
  }
}
