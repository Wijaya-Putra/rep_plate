/// The one place for the text of numbers, dates and times.
/// Display text can round and has thousands separators; text in an input is [plainNumber].
library;

import 'database.dart' show WorkoutSet;
import 'training/tables.dart' show SetType;

/// A number as the user types it, for an input: "25" for 25.0, "2.5", and '' for null.
String plainNumber(num? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');

/// Reads a decimal number typed with a comma or a point. Null for bad input.
double? parseNumber(String? s) => double.tryParse((s ?? '').trim().replaceAll(',', '.'));

/// 6420 -> "6,420" (rounded).
String thousands(num v) => exactNumber(v.round());

/// [v] in full, with thousands separators: 81.25 -> "81.25", 1250.5 -> "1,250.5".
String exactNumber(num v) {
  final [whole, ...decimals] = plainNumber(v).split('.');
  return [whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ','), ...decimals].join('.');
}

/// A lifted or typed weight in full: "81.25 kg".
String formatKg(num v) => '${exactNumber(v)} kg';

/// "1,200" for values of 10 or more, else one decimal ("4.5", "0.3").
String formatAmount(double v) => v.abs() < 10 ? plainNumber(double.parse(v.toStringAsFixed(1))) : thousands(v);

/// Rest time as m:ss, e.g. 1:30; zero is "Off".
String restLabel(Duration d) => d == Duration.zero ? 'Off' : formatMmss(d);

/// A time as m:ss, e.g. 1:30. Minutes do not wrap at 60 (75:09).
String formatMmss(Duration d) => '${d.inMinutes}:${_two(d.inSeconds % 60)}';

/// A total time as h:mm:ss: "2:29:05".
String formatHms(Duration d) => '${d.inHours}:${_two(d.inMinutes % 60)}:${_two(d.inSeconds % 60)}';

/// Reads m:ss input such as "1:45". Returns null for bad input, and for 0:00 unless [allowZero].
Duration? parseMmss(String text, {bool allowZero = false}) {
  final m = RegExp(r'^(\d+):([0-5]\d)$').firstMatch(text.trim());
  if (m == null) return null;
  final d = Duration(minutes: int.parse(m[1]!), seconds: int.parse(m[2]!));
  return d == Duration.zero && !allowZero ? null : d;
}

/// The time of a Set in an input, as m:ss; '' for no time.
String setTimeText(int? seconds) => seconds == null ? '' : formatMmss(Duration(seconds: seconds));

/// Reads the time of a Set in seconds. Null for an empty field (no time) and for text that [isSetTime] refuses.
int? parseSetTime(String text) => parseMmss(text, allowZero: true)?.inSeconds;

/// Whether [text] is m:ss or empty.
bool isSetTime(String text) => text.trim().isEmpty || parseSetTime(text) != null;

/// The message for input that [isSetTime] refuses.
const setTimeMessage = 'Enter a time such as 1:45';

/// The message for a Workout duration that is not m:ss.
const durationMessage = 'Enter the duration as m:ss, such as 52:30';

/// The message for Calories Burnt that is not a number of 0 or more.
const caloriesMessage = 'Type the calories in kcal';

/// Shows in the place of a value of a Set that is not filled in.
const noValue = '–';

/// Target reps: "8 reps", or "12-15 reps" for a Rep Range.
String targetRepsText(int? min, int? max) =>
    min == null ? noValue : '$min${max == null || max == min ? '' : '-$max'} reps';

/// The values of a Set: "80×5", "12 reps", "1:30", "1:30×5 km". A Set without values is [noValue].
/// [weightUnit] adds "kg", and without [repsUnit] reps alone are a plain number.
String setText(WorkoutSet s,
    {String separator = '×', bool weightUnit = false, bool repsUnit = true, bool distanceFirst = false}) {
  final time = s.durationSeconds == null ? null : setTimeText(s.durationSeconds);
  final distance = s.distanceKm == null ? null : '${exactNumber(s.distanceKm!)} km';
  final values = [
    if (s.weightKg != null) weightUnit ? formatKg(s.weightKg!) : exactNumber(s.weightKg!),
    if (s.reps != null) repsUnit && s.weightKg == null ? '${s.reps} reps' : '${s.reps}',
    if (distanceFirst) ...[?distance, ?time] else ...[?time, ?distance],
  ];
  return values.isEmpty ? noValue : values.join(separator);
}

/// [text] of the Set [s] with a "W" in front when it is a Warm-up Set: "W 40×10".
String markWarmUp(WorkoutSet s, String text) => s.type == SetType.warmUp ? 'W $text' : text;

/// Hours of a fast as h:mm: "14:20" for 14 hours and 20 minutes.
String fastingText(Duration d) => '${d.inHours}:${_two(d.inMinutes % 60)}';

/// A 24-hour clock time for minutes after midnight: "12:00".
String clockText(int minute) => '${_two(minute ~/ 60 % 24)}:${_two(minute % 60)}';

/// The 24-hour clock time of [t]: "19:05".
String formatTime(DateTime t) => clockText(t.hour * 60 + t.minute);

/// Local date as yyyy-MM-dd, for AI Prompts, file names and keys.
String isoDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// A full date: "10 Dec 2026".
String longDate(DateTime d) => '${formatDayMonth(d)} ${d.year}';

/// "10 Dec".
String formatDayMonth(DateTime d) => '${d.day} ${monthAbbr(d)}';

/// "Fri 11 Dec".
String dayLabel(DateTime d) => '${weekdayAbbrs[d.weekday - 1]} ${formatDayMonth(d)}';

/// "Mon 7 – Sun 13 Dec", or "Mon 30 Nov – Sun 6 Dec" over two months.
String dayRange(DateTime from, DateTime to) =>
    '${from.month == to.month ? '${weekdayAbbrs[from.weekday - 1]} ${from.day}' : dayLabel(from)} – ${dayLabel(to)}';

String monthAbbr(DateTime d) => monthNames[d.month - 1].substring(0, 3);

const weekdayAbbrs = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'
];

/// "1 food entry", "1,204 food entries".
String countOf(int n, String one, String many) => '${thousands(n)} ${n == 1 ? one : many}';

/// "body only" -> "Body only".
String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _two(int n) => n.toString().padLeft(2, '0');
