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

/// A sheet of 58 px option rows. The [selected] row shows a check. A tap returns the value; null when dismissed.
Future<T?> showOptionSheet<T>(BuildContext context,
        {required String title, String? subtitle, required List<(T, String)> options, T? selected}) =>
    showAppSheet<T>(
      context,
      (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        ..._head(title, subtitle),
        for (final (value, label) in options)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            key: ValueKey('sheet-option-$value'),
            onTap: () => Navigator.pop(context, value),
            child: SizedBox(
              height: 58,
              child: Row(children: [
                Expanded(child: Text(label, style: AppText.body.copyWith(color: AppColors.ink))),
                if (value == selected)
                  Icon(LucideIcons.check, key: ValueKey('sheet-check-$value'), size: 22, color: AppColors.primary),
              ]),
            ),
          ),
      ]),
    );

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
