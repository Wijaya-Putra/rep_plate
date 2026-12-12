/// Local date as yyyy-MM-dd.
String isoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A number as the user types it: "25" for 25.0, "2.5", and '' for null.
String plainNumber(num? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');

/// Rest time such as "1min 30s"; zero is "Off".
String restLabel(Duration d) {
  final m = d.inMinutes, s = d.inSeconds % 60;
  return d == Duration.zero ? 'Off' : [if (m > 0) '${m}min', if (s > 0) '${s}s'].join(' ');
}
