import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design.dart';
import 'ui.dart';

/// The Set type sheet style: [showAppSheet] frame, title, optional subtitle.
List<Widget> _head(String title, String? subtitle, {bool center = false}) => [
      Text(title, style: AppText.sectionTitle, textAlign: center ? TextAlign.center : TextAlign.start),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(subtitle, style: AppText.bodySmall, textAlign: center ? TextAlign.center : TextAlign.start),
      ],
      const SizedBox(height: 12),
    ];

/// A sheet of 58 px option rows. The [selected] row is marked and the [destructive] one is red.
/// A tap returns the value; null when dismissed. Leave [selected] out for a sheet of actions.
Future<T?> showOptionSheet<T>(BuildContext context,
    {required String title, String? subtitle, required List<(T, String)> options, T? selected, T? destructive}) {
  bool isDestructive(T value) => destructive != null && value == destructive;
  return showAppSheet<T>(
    context,
    (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      ..._head(title, subtitle),
      for (final (value, label) in options)
        SheetOptionRow(
          value: value,
          label: label,
          selected: selected == null || isDestructive(value) ? null : value == selected,
          destructive: isDestructive(value),
          onTap: () => Navigator.pop(context, value),
        ),
    ]),
  );
}

/// A row of a sheet, at least 58 px high. The selected one has a check and a light blue fill across the sheet.
class SheetOptionRow extends StatelessWidget {
  SheetOptionRow(
      {required this.value,
      required this.label,
      this.subtitle,
      required this.selected,
      this.destructive = false,
      required this.onTap})
      : super(key: ValueKey('sheet-option-$value'));

  final Object? value;
  final String label;
  final String? subtitle;

  /// Null when the row does something and is not a choice.
  final bool? selected;
  final bool destructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(clipBehavior: Clip.none, children: [
            if (selected == true)
              const Positioned(
                  left: -sheetPadding,
                  right: -sheetPadding,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: AppColors.selectedTint)),
            Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(label,
                        style: AppText.body.copyWith(color: destructive ? AppColors.destructive : AppColors.ink)),
                    if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: AppText.bodySmall)],
                  ]),
                ),
                if (selected == true) ...[
                  const SizedBox(width: 14),
                  Icon(LucideIcons.check, key: ValueKey('sheet-check-$value'), size: 22, color: AppColors.primary),
                ],
              ]),
            ),
          ]),
        ),
      );
}

/// Icon, title, subtitle, a primary button and Cancel. Returns true on confirm, false on Cancel or dismiss.
Future<bool> showConfirmSheet(BuildContext context,
        {required IconData icon,
        required String title,
        String? subtitle,
        required String confirmLabel,
        bool destructive = false}) async =>
    await showAppSheet<bool>(
      context,
      (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Center(child: AppIconChip(icon, size: 48, destructive: destructive)),
        const SizedBox(height: 12),
        ..._head(title, subtitle, center: true),
        const SizedBox(height: 8),
        AppButton(confirmLabel,
            kind: destructive ? AppButtonKind.destructive : AppButtonKind.primary, onPressed: () => Navigator.pop(context, true)),
        const SizedBox(height: 8),
        AppButton('Cancel', kind: AppButtonKind.text, onPressed: () => Navigator.pop(context, false)),
      ]),
    ) ??
    false;

/// The confirm layout with any number of buttons: icon circle, title, text, optional [extra], stacked buttons.
/// [icon] is the icon, circle color and icon color. A tap returns the button's value; null when dismissed.
Future<T?> showActionSheet<T>(BuildContext context,
        {required (IconData, Color, Color) icon,
        required String title,
        String? bold,
        required String body,
        Widget? extra,
        required List<(T, String, AppButtonKind)> actions}) =>
    showAppSheet<T>(
      context,
      (context) {
        final (data, tint, color) = icon;
        return Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          namesRoute: true,
          label: title,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Center(
                child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                    child: Icon(data, size: 24, color: color))),
            const SizedBox(height: 12),
            Text(title, style: AppText.sectionTitle, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text.rich(
                TextSpan(style: AppText.bodySmall, children: [
                  if (bold != null) TextSpan(text: bold, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
                  TextSpan(text: body),
                ]),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            if (extra != null) ...[extra, const SizedBox(height: 12)],
            for (final (value, label, kind) in actions) ...[
              AppButton(label, kind: kind, onPressed: () => Navigator.pop(context, value)),
              const SizedBox(height: 8),
            ],
          ]),
        );
      },
    );

/// A sheet with one text field, Save and Cancel. Returns the text; null when cancelled.
/// With [requireText] an empty field keeps the sheet open on Save. So does a text for which [validator] gives an error.
Future<String?> showInputSheet(BuildContext context,
        {required String title,
        String? label,
        String initial = '',
        String? placeholder,
        TextInputType? keyboardType,
        int maxLines = 1,
        bool requireText = true,
        String? Function(String)? validator}) =>
    showAppSheet<String>(
      context,
      (_) => _InputSheet(
          title: title,
          label: label,
          initial: initial,
          placeholder: placeholder,
          keyboardType: keyboardType,
          maxLines: maxLines,
          requireText: requireText,
          validator: validator),
    );

class _InputSheet extends StatefulWidget {
  const _InputSheet(
      {required this.title,
      required this.label,
      required this.initial,
      required this.placeholder,
      required this.keyboardType,
      required this.maxLines,
      required this.requireText,
      required this.validator});

  final String title;
  final String? label;
  final String initial;
  final String? placeholder;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool requireText;
  final String? Function(String)? validator;

  @override
  State<_InputSheet> createState() => _InputSheetState();
}

// The sheet owns the controller, so the exit animation never uses a disposed one.
class _InputSheetState extends State<_InputSheet> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final error = widget.validator?.call(_text.text);
    if (error != null) return setState(() => _error = error);
    if (widget.requireText && _text.text.trim().isEmpty) return;
    Navigator.pop(context, widget.requireText ? _text.text.trim() : _text.text);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        ..._head(widget.title, null),
        if (widget.label != null) ...[Text(widget.label!, style: AppText.label), const SizedBox(height: 6)],
        ShadInput(
          controller: _text,
          keyboardType: widget.keyboardType,
          autofocus: true,
          maxLines: widget.maxLines,
          placeholder: widget.placeholder == null ? null : Text(widget.placeholder!),
          onSubmitted: widget.maxLines == 1 ? (_) => _save() : null,
        ),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(_error!, style: AppText.bodySmall.copyWith(color: AppColors.destructive)),
        ],
        const SizedBox(height: 14),
        AppButton('Save', onPressed: _save),
        const SizedBox(height: 8),
        AppButton('Cancel', kind: AppButtonKind.text, onPressed: () => Navigator.pop(context)),
      ]);
}
