import 'nutrients.dart';

enum ScanField { energy, protein, carbs, fat }

/// Numbers read from nutrition label text. A null value is missing; [hard] lists fields the user must check.
class LabelScan {
  const LabelScan({this.perG = 100, this.energyKcal, this.proteinG, this.carbsG, this.fatG, this.hard = const {}});

  final double perG;
  final double? energyKcal, proteinG, carbsG, fatG;
  final Set<ScanField> hard;

  /// Values scaled to per 100 g; a missing value stays out (N/A).
  Nutrients toPer100g() => {
        for (final (n, v) in [
          (Nutrient.energyKcal, energyKcal),
          (Nutrient.proteinG, proteinG),
          (Nutrient.carbohydrateG, carbsG),
          (Nutrient.fatG, fatG),
        ])
          if (v != null) n: v * 100 / perG,
      };
}

final _num = RegExp(r'\d[0-9OolI]*(?:[.,][0-9OolI]+)?');
final _perBasis = RegExp(
    r'(?:per|takaran saji|serving size|ukuran porsi|/)\D{0,15}?(\d+(?:[.,]\d+)?)\s*(?:g|gr|ml)\b',
    caseSensitive: false);
final _kcal = RegExp(r'(\d[0-9OolI]*(?:[.,][0-9OolI]+)?)\s*(?:kcal|kkal|cal)\b', caseSensitive: false);
final _kj = RegExp(r'(\d[0-9OolI]*(?:[.,][0-9OolI]+)?)\s*kj\b', caseSensitive: false);

// shortcut: Latin text, Indonesian and English keywords only; add keywords for other languages.
final _keys = {
  ScanField.energy: RegExp(r'energi|energy|calori|kalori|calories'),
  ScanField.protein: RegExp(r'protein'),
  ScanField.carbs: RegExp(r'karbohidrat|carbohydrate|carbs'),
  ScanField.fat: RegExp(r'lemak|fat'),
};
/// Energy such as "1,046" or "1.046": energy never has three decimals, so the mark separates thousands.
final _thousands = RegExp(r'^[1-9]\d{0,2}[.,]\d{3}$');
final _skip = RegExp(r'jenuh|saturat|trans|dari lemak|from fat|unsaturated|tak jenuh');

/// Reads Energy, Protein, Carbs and Fat from OCR text of a nutrition label. Never throws.
LabelScan parseLabelText(String text) {
  final lines = text.split(RegExp(r'[\r\n]+')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  final hard = <ScanField>{};

  double? toNumber(String raw, ScanField f) {
    final fixed = raw.replaceAll(RegExp('[Oo]'), '0').replaceAll(RegExp('[lI]'), '1');
    if (fixed != raw) hard.add(f);
    final thousands = f == ScanField.energy && _thousands.hasMatch(fixed);
    return double.tryParse(fixed.replaceAll(RegExp('[.,]'), thousands ? '' : '.'));
  }

  double? read(ScanField f) {
    for (var i = 0; i < lines.length; i++) {
      final lower = lines[i].toLowerCase();
      if (!_keys[f]!.hasMatch(lower) || _skip.hasMatch(lower)) continue;
      if (f == ScanField.energy) {
        final kcal = _kcal.firstMatch(lines[i]);
        if (kcal != null) return toNumber(kcal.group(1)!, f);
        final kj = _kj.firstMatch(lines[i]);
        if (kj != null) {
          final v = toNumber(kj.group(1)!, f);
          return v == null ? null : (v / 4.184).roundToDouble();
        }
      }
      final tail = lines[i].substring(_keys[f]!.firstMatch(lower)!.end);
      var m = _num.firstMatch(tail);
      if (m == null && i + 1 < lines.length) {
        final next = lines[i + 1].toLowerCase();
        // The next line must not be another nutrient's row, else its number belongs to that nutrient.
        if (!_keys.values.any((k) => k.hasMatch(next)) && !_skip.hasMatch(next)) m = _num.firstMatch(lines[i + 1]);
      }
      if (m != null && RegExp(r'\d').hasMatch(m.group(0)!)) return toNumber(m.group(0)!, f);
    }
    return null;
  }

  final values = {for (final f in ScanField.values) f: read(f)};
  for (final f in ScanField.values) {
    if (values[f] == null) hard.add(f);
  }
  // shortcut: with several bases (serving size and per 100 g) the per 100 g one wins; a two-column label read as the serving column is not detected.
  final bases = [for (final b in _perBasis.allMatches(text)) double.tryParse(b.group(1)!.replaceAll(',', '.'))]
      .whereType<double>()
      .where((v) => v > 0)
      .toList();
  final perG = bases.contains(100.0) ? 100.0 : (bases.isEmpty ? null : bases.first);
  return LabelScan(
    perG: perG ?? 100,
    energyKcal: values[ScanField.energy],
    proteinG: values[ScanField.protein],
    carbsG: values[ScanField.carbs],
    fatG: values[ScanField.fat],
    hard: hard,
  );
}
