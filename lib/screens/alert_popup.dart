import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../design.dart';
import 'format_home.dart';
import 'sheets.dart';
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
  final ok = await showActionSheet<bool>(context,
      icon: icon,
      title: title,
      bold: bold,
      body: body,
      extra: extra,
      actions: [
        (true, confirm, destructive ? AppButtonKind.destructive : AppButtonKind.primary),
        if (cancel) (false, 'Cancel', AppButtonKind.text),
      ]);
  return ok == true;
}

/// "1 food entry", "1,204 food entries".
String countOf(int n, String one, String many) => '${thousands(n)} ${n == 1 ? one : many}';

/// "a", "a and b", "a, b and c".
String joinAnd(List<String> parts) => parts.length < 2
    ? parts.join()
    : '${parts.sublist(0, parts.length - 1).join(', ')} and ${parts.last}';
