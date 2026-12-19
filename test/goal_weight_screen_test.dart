import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/main.dart';

void main() {
  late AppLayer app;

  Future<void> open(WidgetTester tester, Goal goal) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    final p = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80, activity: ActivityLevel.moderate,
        goal: goal, rateKgPerWeek: goal == Goal.maintain ? 0 : 0.5);
    await tester.pumpWidget(ShadApp(home: ProfileScreen(app: app, initial: p)));
    await tester.pump();
  }

  Finder goalField() => find.widgetWithText(ShadInputFormField, 'Goal Weight (optional)');

  testWidgets('shows the field and a finish date', (tester) async {
    await open(tester, Goal.lose);
    expect(goalField(), findsOneWidget);
    expect(find.textContaining('Estimated finish'), findsNothing);
    await tester.enterText(find.descendant(of: goalField(), matching: find.byType(EditableText)), '75');
    await tester.pump();
    expect(find.textContaining('Estimated finish'), findsOneWidget);
  });

  testWidgets('a wrong-side value shows the error and blocks Save', (tester) async {
    await open(tester, Goal.lose);
    await tester.enterText(find.descendant(of: goalField(), matching: find.byType(EditableText)), '90');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('For Lose, Goal Weight must be below your weight of 80 kg'), findsOneWidget);
    expect(await tester.runAsync(app.profile), isNull);
  });

  testWidgets('a right-side value saves', (tester) async {
    await open(tester, Goal.lose);
    await tester.enterText(find.descendant(of: goalField(), matching: find.byType(EditableText)), '75');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    expect((await tester.runAsync(app.profile))!.goalWeightKg, 75);
  });

  testWidgets('Maintain hides the field', (tester) async {
    await open(tester, Goal.maintain);
    expect(goalField(), findsNothing);
  });
}
