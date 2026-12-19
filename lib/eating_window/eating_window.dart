/// The fast:eat split. Stored in the window length, so a preset is only a name for a length.
enum EatingPreset {
  fast16('16:8', 8 * 60),
  fast18('18:6', 6 * 60),
  fast20('20:4', 4 * 60),
  custom('Custom', null);

  const EatingPreset(this.label, this.length);
  final String label;

  /// Eating minutes; null for Custom.
  final int? length;
}

/// The daily eating time range. [start] and [length] are minutes; the end is [start] plus [length] and can fall
/// after midnight. Start and end move together: the length stays until the user sets it.
class EatingWindow {
  const EatingWindow({required this.start, required this.length});

  factory EatingWindow.preset(EatingPreset p, {required int start}) =>
      EatingWindow(start: start, length: p.length!);

  static const day = 24 * 60;

  final int start, length;

  int get end => (start + length) % day;

  EatingPreset get preset =>
      EatingPreset.values.where((p) => p.length == length).firstOrNull ?? EatingPreset.custom;

  EatingWindow withStart(int minute) => EatingWindow(start: minute, length: length);

  EatingWindow withEnd(int minute) => EatingWindow(start: (minute - length) % day, length: length);

  EatingWindow withLength(int minutes) => EatingWindow(start: start, length: minutes);

  /// Whether [t] falls in the window, also when the window crosses midnight.
  bool contains(DateTime t) => (t.hour * 60 + t.minute - start) % day < length;
}
