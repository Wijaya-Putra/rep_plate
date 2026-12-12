import 'package:flutter/widgets.dart';

import '../design.dart';

const weekdayAbbrs = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const monthAbbrs = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'
];

/// "Fri 11 Dec".
String dayLabel(DateTime d) => '${weekdayAbbrs[d.weekday - 1]} ${d.day} ${monthAbbrs[d.month - 1]}';

String monthAbbr(DateTime d) => monthAbbrs[d.month - 1];

/// "body only" -> "Body only".
String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// 6420 -> "6,420" (rounded).
String thousands(num v) {
  final s = v.round().abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return v.round() < 0 ? '-$s' : s;
}

/// Big number with a smaller unit, as in the design (Barlow Condensed is not bundled).
Widget bigNumber(String value, String unit,
        {required double size, required double unitSize, Color color = AppColors.ink, Color? unitColor}) =>
    Text.rich(
      TextSpan(
        style: AppText.stat.copyWith(fontSize: size, height: 1.0, color: color),
        children: [
          TextSpan(text: value),
          if (unit.isNotEmpty)
            TextSpan(
                text: unit,
                style: TextStyle(fontSize: unitSize, fontWeight: FontWeight.w600, color: unitColor ?? color)),
        ],
      ),
    );
