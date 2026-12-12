import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design.dart';
import 'ui.dart';

/// One numbered step in the AI Prompt card (design "Meal photo" screen).
class PromptStep extends StatelessWidget {
  const PromptStep(this.number, this.title, {super.key, required this.children});

  final int number;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          child: Text('$number', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(title, style: AppText.cardTitle)),
            for (final c in children) ...[const SizedBox(height: 10), c],
          ]),
        ),
      ]);
}

/// Tinted "Copy prompt" button that copies [text] and shows a toast.
class CopyPromptButton extends StatelessWidget {
  const CopyPromptButton(this.text, {super.key, this.label = 'Copy prompt'});

  final String text;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: ShadButton(
          height: 44,
          backgroundColor: AppColors.primaryTint,
          foregroundColor: AppColors.primaryDark,
          hoverBackgroundColor: AppColors.primaryBarSoft,
          leading: const Icon(LucideIcons.copy, size: 18),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) showToast(context, 'Prompt copied');
          },
          child: fitLabel(Text(label)),
        ),
      );
}

/// The three-step card: copy, ask the AI app, paste the reply.
class PromptCard extends StatelessWidget {
  const PromptCard({super.key, required this.prompt, required this.askText, required this.reply, required this.onCheck});

  final String prompt;
  final String askText;
  final TextEditingController reply;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          PromptStep(1, 'Copy the prompt', children: [CopyPromptButton(prompt)]),
          const SizedBox(height: 16),
          PromptStep(2, 'Ask your AI app', children: [Text(askText, style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14))]),
          const SizedBox(height: 16),
          PromptStep(3, 'Paste the reply here', children: [
            ShadTextarea(controller: reply, minHeight: 88, placeholder: const Text('Paste the AI reply')),
            AppButton('Check reply', kind: AppButtonKind.outline, small: true, onPressed: onCheck),
          ]),
        ]),
      );
}
