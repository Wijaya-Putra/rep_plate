import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  late AppLayer app;
  late Map<String, int> slot;
  late Food rice, mystery;
  setUp(() async {
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    slot = {for (final s in await app.foodLog.mealSlots()) s.name: s.id};
    rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200, Nutrient.proteinG: 4});
    mystery = await app.nutrition.addFood('Mystery', FoodSource.label, {Nutrient.energyKcal: 100});
  });
  tearDown(() => app.close());

  test('month lists days newest first with totals, N/A counts and Meal Slot groups', () async {
    await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 10, 8), slot: slot['Breakfast']!);
    await app.foodLog.log(rice, grams: 50, at: DateTime(2026, 12, 10, 12), slot: slot['Lunch']!);
    await app.foodLog.log(mystery, grams: 100, at: DateTime(2026, 12, 10, 13), slot: slot['Lunch']!);
    await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 3, 8), slot: slot['Breakfast']!);
    await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 11, 30, 8), slot: slot['Breakfast']!);

    final days = await app.foodLog.month(DateTime(2026, 12, 20));
    expect(days.map((d) => d.day), [DateTime(2026, 12, 10), DateTime(2026, 12, 3)]);

    final d = days.first;
    expect(d.totals[Nutrient.energyKcal].toString(), '400 kcal');
    expect(d.totals[Nutrient.proteinG].toString(), '6 g · 1 N/A');
    expect([for (final (s, es) in d.groups) '${s.name}: ${es.map((e) => e.foodName).join(', ')}'],
        ['Breakfast: Rice', 'Lunch: Rice, Mystery']);
  });
}
