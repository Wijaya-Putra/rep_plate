import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/eating_window/eating_window.dart';

int hm(int h, [int m = 0]) => h * 60 + m;

void main() {
  test('a preset sets the length: 16:8 eats for 8 hours', () {
    final w = EatingWindow.preset(EatingPreset.fast16, start: hm(12));
    expect(w.end, hm(20));
    expect(EatingWindow.preset(EatingPreset.fast20, start: hm(14)).end, hm(18));
  });

  test('moving the start moves the end and keeps the length', () {
    final w = const EatingWindow(start: 12 * 60, length: 8 * 60).withStart(hm(10, 30));
    expect((w.start, w.end, w.length), (hm(10, 30), hm(18, 30), hm(8)));
  });

  test('moving the end moves the start and keeps the length', () {
    final w = const EatingWindow(start: 12 * 60, length: 8 * 60).withEnd(hm(21));
    expect((w.start, w.end, w.length), (hm(13), hm(21), hm(8)));
  });

  test('the window can cross midnight', () {
    final w = const EatingWindow(start: 12 * 60, length: 8 * 60).withStart(hm(20));
    expect(w.end, hm(4));
    expect(w.contains(DateTime(2026, 12, 1, 23, 30)), isTrue);
    expect(w.contains(DateTime(2026, 12, 1, 3, 59)), isTrue);
    expect(w.contains(DateTime(2026, 12, 1, 4)), isFalse);
    expect(w.contains(DateTime(2026, 12, 1, 19, 59)), isFalse);
    expect(const EatingWindow(start: 12 * 60, length: 8 * 60).withEnd(hm(3)).start, hm(19));
  });

  test('the start is in the window and the end is not', () {
    const w = EatingWindow(start: 12 * 60, length: 8 * 60);
    expect(w.contains(DateTime(2026, 12, 1, 12)), isTrue);
    expect(w.contains(DateTime(2026, 12, 1, 20)), isFalse);
  });

  test('the length gives the preset, or Custom', () {
    expect(const EatingWindow(start: 0, length: 6 * 60).preset, EatingPreset.fast18);
    expect(const EatingWindow(start: 0, length: 7 * 60).preset, EatingPreset.custom);
  });

  test('the settings keep the window, and it is off at first', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(app.close);
    var s = await app.settings.read();
    expect((s.eatingWindowOn, s.eatingWindow.start, s.eatingWindow.length), (false, hm(12), hm(8)));
    await app.settings.save(eatingWindowOn: true, eatingWindow: const EatingWindow(start: 1320, length: 360));
    s = await app.settings.read();
    expect((s.eatingWindowOn, s.eatingWindow.start, s.eatingWindow.length), (true, 1320, 360));
  });

  test('the fast runs from the last entry before now', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(app.close);
    expect(await app.foodLog.lastEatenBefore(DateTime(2026, 12, 2, 12)), isNull);
    final rice = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 200});
    final slot = (await app.foodLog.mealSlots()).first.id;
    await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 1, 21, 40), slot: slot);
    await app.foodLog.log(rice, grams: 100, at: DateTime(2026, 12, 2, 13), slot: slot);
    expect(await app.foodLog.lastEatenBefore(DateTime(2026, 12, 2, 12)), DateTime(2026, 12, 1, 21, 40));
  });
}
