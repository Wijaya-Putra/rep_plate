import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  final day = DateTime(2026, 12, 10);
  final noon = DateTime(2026, 12, 10, 12, 30);

  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  Future<FoodLogEntry> only([DateTime? d]) async => (await app.foodLog.entries(d ?? day)).single;

  test('a Quick Add has the typed totals, no Food, Low accuracy and N/A macros', () async {
    await app.foodLog.quickAdd('  ', {Nutrient.energyKcal: 650, Nutrient.proteinG: 30}, at: noon, slot: 1);

    final e = await only();
    expect((e.foodName, e.foodId, e.isQuickAdd, e.slotId), ('Quick add', null, true, 1));
    expect((e.amount(Nutrient.energyKcal), e.amount(Nutrient.proteinG), e.amount(Nutrient.fatG)), (650, 30, null));
    expect(e.accuracy.level, AccuracyLevel.low);
    expect(await app.nutrition.foods(), isEmpty);
    expect((await app.foodLog.dayTotals(day))[Nutrient.fatG].toString(), 'N/A');
  });

  test('calories are required', () async {
    expect(() => app.foodLog.quickAdd('Buffet', {Nutrient.proteinG: 30}, at: noon, slot: 1), throwsArgumentError);
    expect(await app.foodLog.entries(day), isEmpty);
  });

  test('a Quick Add can be changed; a removed macro becomes N/A', () async {
    final id = await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650, Nutrient.proteinG: 30}, at: noon, slot: 1);

    await app.foodLog.updateQuickAdd(id, 'Wedding', {Nutrient.energyKcal: 800, Nutrient.fatG: 20},
        at: DateTime(2026, 12, 9, 19), slot: 2);

    final e = await only(DateTime(2026, 12, 9));
    expect((e.foodName, e.slotId), ('Wedding', 2));
    expect((e.amount(Nutrient.energyKcal), e.amount(Nutrient.proteinG), e.amount(Nutrient.fatG)), (800, null, 20));
  });

  test('a Quick Add survives a day copy and a backup round trip', () async {
    await app.foodLog.quickAdd('Buffet', {Nutrient.energyKcal: 650}, at: noon, slot: 1);
    await app.foodLog.copyDay(from: day, to: DateTime(2026, 12, 11));
    final file = await app.backup.export();
    await app.dataDeletion.delete({DeleteCategory.foodEntries});
    expect(await app.foodLog.entries(day), isEmpty);
    await app.backup.import(file);

    final copy = await only(DateTime(2026, 12, 11));
    expect((copy.foodName, copy.isQuickAdd, copy.amount(Nutrient.energyKcal)), ('Buffet', true, 650));
    expect((await only()).isQuickAdd, true);
  });

  testWidgets('from no results: add calories only, then edit and delete from the diary', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 2; i++) {
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await settle();
    }

    Finder rich(String text) => find.text(text, findRichText: true);
    Finder field(int i) => find.byType(EditableText).at(i);
    Future<FoodLogEntry> saved() async => (await tester.runAsync(only))!;

    await tester.pumpWidget(ShadApp(home: ShadToaster(child: FoodTab(app: app, now: noon))));
    await settle();
    await tap(find.text('Log food'));
    await tester.enterText(field(0), 'ayam bakar madu');
    await settle();
    await tap(find.text('Just add calories'));
    expect(find.text("For when you only know the calories, like a meal out. It won't be saved as a food."),
        findsOneWidget);

    await tap(find.text('Add to Lunch'));
    expect(find.text('Enter calories above 0'), findsOneWidget);
    await tester.enterText(field(0), '650');
    await tap(find.text('Add to Lunch'));
    expect(find.text('Quick add added to Lunch'), findsOneWidget);
    expect(find.text('Done · 1 added'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    await tap(find.text('Done · 1 added'));

    expect(rich('Lunch · 650 kcal · 0 g sugar · 1 N/A'), findsOneWidget);
    expect(rich('Quick add'), findsOneWidget); // no amount after the name

    await tap(rich('Quick add'));
    expect(find.text('Edit entry'), findsOneWidget);
    expect(tester.widget<EditableText>(field(1)).controller.text, isEmpty); // the default name is not typed text
    await tester.enterText(field(0), '700');
    await tester.enterText(field(1), 'Buffet');
    await tester.enterText(field(2), '32,5');
    await tap(find.text('Save changes'));
    expect(rich('Buffet'), findsOneWidget);
    var e = await saved();
    expect((e.amount(Nutrient.energyKcal), e.amount(Nutrient.proteinG), e.amount(Nutrient.carbohydrateG)),
        (700, 32.5, null));

    await tap(rich('Buffet'));
    await tester.ensureVisible(find.text('Delete entry'));
    await tap(find.text('Delete entry'));
    expect(await tester.runAsync(() => app.foodLog.entries(day)), isEmpty);
  });
}
