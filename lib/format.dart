/// Local date as yyyy-MM-dd.
String isoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A number as the user types it: "25" for 25.0, "2.5", and '' for null.
String plainNumber(num? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');

/// Rest time as m:ss, e.g. 1:30; zero is "Off".
String restLabel(Duration d) => d == Duration.zero ? 'Off' : formatMmss(d);

/// A time as m:ss, e.g. 1:30. Minutes do not wrap at 60 (75:09).
String formatMmss(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Reads m:ss input such as "1:45". Returns null for bad input, and for 0:00 unless [allowZero].
Duration? parseMmss(String text, {bool allowZero = false}) {
  final m = RegExp(r'^(\d+):([0-5]\d)$').firstMatch(text.trim());
  if (m == null) return null;
  final d = Duration(minutes: int.parse(m[1]!), seconds: int.parse(m[2]!));
  return d == Duration.zero && !allowZero ? null : d;
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A date such as "12 Mar 2026".
String longDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
