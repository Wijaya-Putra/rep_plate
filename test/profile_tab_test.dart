import 'dart:ui' show Size;
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/backup_screen.dart';
import 'package:rep_plate/screens/delete_data_screen.dart';
import 'package:rep_plate/screens/meal_slots_screen.dart';
import 'package:rep_plate/screens/profile_shortcuts.dart';
import 'package:rep_plate/screens/weight_screen.dart';
import 'package:rep_plate/screens/saved_foods_screen.dart';
import 'package:rep_plate/screens/saved_meals_screen.dart';
import 'package:rep_plate/screens/targets_screen.dart';
import 'package:drift/native.dart';

import 'shell_test.dart' show profile;

void main() {
  late AppLayer app;

  Future<void> openProfile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(RepPlateApp(app: app));
    // Past the splash.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
  }

  testWidgets('shows Goal card and the settings groups', (tester) async {
    await openProfile(tester);
    expect(find.textContaining('Gain'), findsWidgets);
    for (final t in ['Statistics', 'Measures', 'Calendar']) {
      expect(find.text(t), findsOneWidget);
    }
    for (final t in ['Profile and Goal', 'Calorie Target', 'Meal Slots', 'Saved Foods', 'Saved Meals', 'Backup', 'Delete data']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets('each setting opens its screen', (tester) async {
    await openProfile(tester);
    final screens = {
      'Calorie Target': TargetsScreen,
      'Meal Slots': MealSlotsScreen,
      'Saved Foods': SavedFoodsScreen,
      'Saved Meals': SavedMealsScreen,
      'Backup': BackupScreen,
      'Delete data': DeleteDataScreen,
    };
    for (final e in screens.entries) {
      await tester.tap(find.text(e.key));
      await tester.pumpAndSettle();
      expect(find.byType(e.value), findsOneWidget, reason: e.key);
      await tester.tap(find.byIcon(LucideIcons.arrowLeft));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Profile and Goal'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('grid cards open their pages', (tester) async {
    await openProfile(tester);
    final pages = {
      'Statistics': StatisticsPage,
      'Measures': WeightScreen,
      'Calendar': CalendarPage,
    };
    for (final e in pages.entries) {
      await tester.tap(find.text(e.key));
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(e.value), findsOneWidget, reason: e.key);
      await tester.tap(find.byIcon(LucideIcons.arrowLeft));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('editing Profile and Goal updates the Profile summary at once', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Profile and Goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lose'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lose'), findsOneWidget);
    expect((await tester.runAsync(app.profile))!.goal, Goal.lose);
  });

  testWidgets('Delete all data works after typing DELETE', (tester) async {
    await openProfile(tester);
    await tester.runAsync(() => app.review.logWeight(70, date: DateTime(2026, 12, 10)));
    // The tabs reload after the change; let their queries finish before the test clock goes on.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.tap(find.text('Delete data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all data…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();
    expect(find.text('Type DELETE to confirm'), findsOneWidget, reason: 'disabled until DELETE is typed');
    await tester.enterText(find.byType(EditableText), 'DELETE');
    await tester.pump();
    await tester.tap(find.text('Delete everything'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(app.review.weightEntries), isEmpty);
    expect((await tester.runAsync(app.profile)), isNotNull);
  });
}
