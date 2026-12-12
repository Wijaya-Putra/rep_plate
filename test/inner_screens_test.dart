import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/food_log_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  testWidgets('Food form checks the name, then saves', (t) async {
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ShadApp(home: FoodFormScreen(app: app)));
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'Rice');
    await t.tap(find.text('Save and log it'));
    await t.pumpAndSettle();
    expect((await app.nutrition.foods()).map((f) => f.name), ['Rice']);
  });

  testWidgets('Entry screen logs a Food in grams', (t) async {
    final food = await app.nutrition.addFood('Rice', FoodSource.label, {Nutrient.energyKcal: 130});
    await t.pumpWidget(ShadApp(home: EntryScreen(app: app, foodName: food.name, food: food)));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText).first, '200');
    await t.tap(find.textContaining('Add to'));
    await t.pumpAndSettle();
    expect((await app.foodLog.entries(DateTime.now())).single.grams, 200);
  });
}
