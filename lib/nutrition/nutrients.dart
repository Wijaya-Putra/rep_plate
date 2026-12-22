import 'package:drift/drift.dart';

import '../format.dart';

/// Where a Food's values come from. Stored as index: append only.
enum FoodSource { label, estimate, mealPhoto, tkpi, barcode, quickAdd }

/// Enum names equal the column getters in NutrientColumns.
enum Nutrient {
  energyKcal('Energy', 'kcal'),
  proteinG('Protein', 'g'),
  carbohydrateG('Carbohydrates', 'g'),
  sugarG('Sugar', 'g'),
  fiberG('Fiber', 'g'),
  fatG('Fat', 'g'),
  saturatedFatG('Saturated fat', 'g'),
  sodiumMg('Sodium', 'mg'),
  cholesterolMg('Cholesterol', 'mg', core: false),
  potassiumMg('Potassium', 'mg', core: false),
  calciumMg('Calcium', 'mg', core: false),
  phosphorusMg('Phosphorus', 'mg', core: false),
  ironMg('Iron', 'mg', core: false),
  zincMg('Zinc', 'mg', core: false),
  copperMg('Copper', 'mg', core: false),
  vitaminAUg('Vitamin A', 'µg', core: false),
  thiaminMg('Thiamin', 'mg', core: false),
  riboflavinMg('Riboflavin', 'mg', core: false),
  niacinMg('Niacin', 'mg', core: false),
  vitaminCMg('Vitamin C', 'mg', core: false);

  const Nutrient(this.label, this.unit, {this.core = true});
  final String label;
  final String unit;

  /// Core nutrients always show; optional ones only when a value exists.
  final bool core;

  /// The most that 100 g of a Food can hold: pure fat has 900 kcal, and no nutrient weighs more than the Food.
  /// Null for the small ones in mg and µg.
  double? get maxPer100g => switch (unit) { 'kcal' => 900, 'g' => 100, _ => null };

  /// SQL column name (Drift snake_case of [name]).
  String get column => name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');
}

/// Nutrient values; an absent key is N/A.
typedef Nutrients = Map<Nutrient, double>;

/// Reads the nutrient columns of any row of a table with NutrientColumns.
Nutrients nutrientsOf(DataClass row) {
  final json = row.toJson();
  return {
    for (final n in Nutrient.values)
      if (json[n.name] != null) n: (json[n.name] as num).toDouble(),
  };
}

/// Column values for an insert or update; every missing nutrient is written as NULL.
Map<String, Expression> nutrientColumns(Nutrients values) =>
    {for (final n in Nutrient.values) n.column: Variable<double>(values[n])};

/// Sum of one nutrient over many amounts, with the count of N/A values left out.
class NutrientTotal {
  const NutrientTotal(this.nutrient, this.sum, this.valueCount, this.naCount);
  final Nutrient nutrient;
  final double sum;

  /// Amounts that had a value, and amounts left out as N/A.
  final int valueCount, naCount;

  /// True when there were amounts and none had a value: the total is N/A, not 0.
  bool get isNA => valueCount == 0 && naCount > 0;

  /// How many N/A values a total with a number leaves out.
  int get leftOut => isNA ? 0 : naCount;

  /// "N/A" when every amount was N/A; "1,200 mg · 3 N/A" when some were.
  @override
  String toString() {
    if (isNA) return 'N/A';
    final value = '${formatAmount(sum)} ${nutrient.unit}';
    return naCount > 0 ? '$value · $naCount N/A' : value;
  }
}

/// Totals for each nutrient over [amounts] (each map is one eaten amount, not per 100 g).
Map<Nutrient, NutrientTotal> totalsOf(Iterable<Nutrients> amounts) => {
      for (final n in Nutrient.values)
        n: NutrientTotal(
          n,
          amounts.fold(0.0, (s, a) => s + (a[n] ?? 0)),
          amounts.where((a) => a[n] != null).length,
          amounts.where((a) => a[n] == null).length,
        ),
    };
