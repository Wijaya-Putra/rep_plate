import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';

void main() {
  test('Indonesian label with comma decimals and kkal', () {
    final s = parseLabelText('''
INFORMASI NILAI GIZI
Takaran saji 30 g
Energi total 120 kkal
Lemak total 2,5 g 4%
Lemak jenuh 1 g
Protein 3,5 g 6%
Karbohidrat total 21 g 7%
Gula 8 g
Natrium 90 mg''');
    expect(s.perG, 30);
    expect(s.energyKcal, 120);
    expect(s.fatG, 2.5);
    expect(s.proteinG, 3.5);
    expect(s.carbsG, 21);
    expect(s.hard, isEmpty);
  });

  test('English label per 100 g, kJ and kcal on one line', () {
    final s = parseLabelText('''
Nutrition Facts
Per 100 g
Energy 1046 kJ / 250 kcal
Fat 10 g
of which saturates 4 g
Carbohydrate 30 g
Protein 8 g''');
    expect(s.perG, 100);
    expect(s.energyKcal, 250);
    expect(s.fatG, 10);
    expect(s.carbsG, 30);
    expect(s.proteinG, 8);
  });

  test('kJ only is converted to kcal', () {
    final s = parseLabelText('Per 100 g\nEnergy 1046 kJ\nProtein 8 g\nCarbohydrate 30 g\nFat 10 g');
    expect(s.energyKcal, 250);
    expect(s.hard, isEmpty);
  });

  test('value on the next line is found', () {
    final s = parseLabelText('Protein\n12 g\nFat 1 g\nCarbs 2 g\nCalories 70');
    expect(s.proteinG, 12);
    expect(s.energyKcal, 70);
  });

  test('a missing value is null and flagged hard to read; default per is 100', () {
    final s = parseLabelText('Energy 90 kcal\nProtein 3 g\nFat 1 g');
    expect(s.carbsG, isNull);
    expect(s.hard, {ScanField.carbs});
    expect(s.perG, 100);
  });

  test('OCR letter-for-digit mistakes are fixed and flagged', () {
    final s = parseLabelText('Energy 12O kcal\nProtein 3 g\nCarbohydrate 1l g\nFat 1 g');
    expect(s.energyKcal, 120);
    expect(s.carbsG, 11);
    expect(s.hard, {ScanField.energy, ScanField.carbs});
  });

  test('toPer100g scales serving values and skips missing ones', () {
    final s = parseLabelText('Serving size 25 g\nEnergy 120 kcal\nProtein 2 g\nFat 5 g');
    final v = s.toPer100g();
    expect(v[Nutrient.energyKcal], 480);
    expect(v[Nutrient.proteinG], 8);
    expect(v.containsKey(Nutrient.carbohydrateG), isFalse);
  });

  test('empty text flags everything', () {
    expect(parseLabelText('').hard, ScanField.values.toSet());
  });

  test('serving size listed before per 100 g uses the per 100 g basis', () {
    final s = parseLabelText('Serving size 30 g\nPer 100 g\nEnergy 400 kcal\nProtein 10 g\nCarbohydrate 60 g\nFat 8 g');
    expect(s.perG, 100);
    expect(s.toPer100g()[Nutrient.energyKcal], 400);
  });

  test('next line with its own nutrient keyword is not borrowed', () {
    final s = parseLabelText('Protein\nFat 1 g\nCarbs 2 g\nCalories 70');
    expect(s.proteinG, isNull);
    expect(s.fatG, 1);
    expect(s.hard, {ScanField.protein});
  });

  test('a thousands separator in energy is not a decimal mark', () {
    double? energy(String line) => parseLabelText('Per 100 g\n$line').energyKcal;
    expect(energy('Energy 1,046 kcal'), 1046);
    expect(energy('Energi total 1.046 kkal'), 1046);
    expect(energy('Energy 4,184 kJ'), 1000);
    expect(energy('Energy 52,5 kcal'), 52.5);
    expect(energy('Energy 0.125 kcal'), 0.125);
  });
}
