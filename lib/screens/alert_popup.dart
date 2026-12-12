import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design.dart';
import 'format_home.dart';
import 'ui.dart';

/// The icon circle at the top of an alert popup: icon, circle color, icon color.
const popupTrash = (LucideIcons.trash2, AppColors.destructiveTint, AppColors.destructive);
const popupError = (LucideIcons.triangleAlert, AppColors.destructiveTint, AppColors.destructive);
const popupWarning = (LucideIcons.triangleAlert, AppColors.warningTint, AppColors.warningInk);
const popupDone = (LucideIcons.check, AppColors.successTint, AppColors.success);

/// Alert popup of the design: icon circle, title, text and stacked buttons. True when the user taps [confirm].
/// [bold] shows in ink in front of [body]. [extra] sits between the text and the buttons.
Future<bool> showAlertPopup(BuildContext context,
    {required (IconData, Color, Color) icon,
    required String title,
    String? bold,
    required String body,
    Widget? extra,
    required String confirm,
    bool destructive = false,
    bool cancel = true}) async {
  final (data, tint, color) = icon;
  final ok = await showShadDialog<bool>(
    context: context,
    builder: (context) => Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: title,
      child: ShadDialog.alert(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            child: Icon(data, size: 24, color: color),
          ),
          Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.ink)),
          Text.rich(TextSpan(style: AppText.bodySmall.copyWith(fontSize: 15, height: 22 / 15), children: [
            if (bold != null)
              TextSpan(text: bold, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
            TextSpan(text: body),
          ])),
          ?extra,
          Column(spacing: 6, children: [
            ShadButton.raw(
              variant: destructive ? ShadButtonVariant.destructive : ShadButtonVariant.primary,
              width: double.infinity,
              height: 48,
              onPressed: () => Navigator.pop(context, true),
              child: fitLabel(Text(confirm)),
            ),
            if (cancel)
              ShadButton.ghost(
                width: double.infinity,
                foregroundColor: AppColors.ink,
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
          ]),
        ]),
      ),
    ),
  );
  return ok == true;
}

/// "1 food entry", "1,204 food entries".
String countOf(int n, String one, String many) => '${thousands(n)} ${n == 1 ? one : many}';

/// "a", "a and b", "a, b and c".
String joinAnd(List<String> parts) => parts.length < 2
    ? parts.join()
    : '${parts.sublist(0, parts.length - 1).join(', ')} and ${parts.last}';
