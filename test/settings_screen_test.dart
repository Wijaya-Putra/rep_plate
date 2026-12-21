import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/about_screen.dart';
import 'package:rep_plate/screens/settings_screen.dart';
import 'package:rep_plate/screens/ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'shell_test.dart' show profile;

void main() {
  late AppLayer app;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(RepPlateApp(app: app));
    await settle(tester); // past the splash
    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.tap(find.byIcon(LucideIcons.settings));
    await settle(tester);
  }

  testWidgets('the Profile tab opens Settings; every option changes and shows the new value', (tester) async {
    await open(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('1:30'), findsOneWidget);
    expect(find.text('lb'), findsNothing);

    await tester.tap(find.text('Default Rest Timer'));
    await settle(tester);
    await tester.tap(find.text('2:30'));
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('2:30'), findsOneWidget);

    await tester.tap(find.text('Keep screen on during workouts'));
    await settle(tester);
    expect(find.text('Soft sound'), findsOneWidget);
    await tester.tap(find.text('Rest end alert'));
    await settle(tester);
    await tester.tap(find.text('Alarm sound'));
    await settle(tester);
    expect(find.text('Alarm sound'), findsOneWidget);
    expect(tester.widgetList<ShadSwitch>(find.byType(ShadSwitch)).first.value, false);

    final s = (await tester.runAsync(app.settings.read))!;
    expect((s.defaultRest.inSeconds, s.keepScreenOn, s.restEndAlert), (150, false, RestEndAlert.alarmSound));

    await tester.tap(find.text('About Rep & Plate'));
    await settle(tester);
    expect(find.byType(AboutScreen), findsOneWidget);
  });

  testWidgets('the Calories Burnt switch is on by default and saves', (tester) async {
    await open(tester);
    final tile = find.ancestor(of: find.text('Add Calories Burnt to calories left'), matching: find.byType(AppTile));
    bool shown() =>
        tester.widget<ShadSwitch>(find.descendant(of: tile, matching: find.byType(ShadSwitch))).value;
    expect(shown(), isTrue);
    await tester.tap(find.text('Add Calories Burnt to calories left'));
    await settle(tester);
    expect(shown(), isFalse);
    expect((await tester.runAsync(app.settings.read))!.addBurntToLeft, isFalse);
  });

  testWidgets('the first day of the week moves the week strip, the calendar and the date picker', (tester) async {
    await open(tester);
    await tester.tap(find.text('First day of the week'));
    await settle(tester);
    await tester.tap(find.text('Sunday'));
    await settle(tester);
    expect(find.text('Sunday'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.arrowLeft));
    await settle(tester);

    bool sundayFirst() =>
        tester.getCenter(find.text('Sun').first).dx < tester.getCenter(find.text('Mon').first).dx;
    await tester.tap(find.text('Calendar'));
    await settle(tester);
    expect(sundayFirst(), isTrue);
    await tester.tap(find.byIcon(LucideIcons.arrowLeft));
    await settle(tester);

    await tester.tap(find.text('Food'));
    await settle(tester);
    expect(sundayFirst(), isTrue);

    pickDate(tester.element(find.text('Diary')),
        title: 'Date', initial: DateTime(2026, 12, 12), first: DateTime(2026), last: DateTime(2027));
    await settle(tester);
    expect(tester.getCenter(find.text('Su')).dx, lessThan(tester.getCenter(find.text('Mo')).dx));
  });

  testWidgets('reminders are off; the switch turns one on and a tap on the row changes its times', (tester) async {
    await open(tester);
    expect(find.text('12:30 and 19:30'), findsOneWidget);
    expect(find.text('Mondays at 07:00'), findsOneWidget);
    Iterable<bool> switches() => tester.widgetList<ShadSwitch>(find.byType(ShadSwitch)).map((s) => s.value).skip(2);
    expect(switches(), [false, false]);

    await tester.tap(find.byType(ShadSwitch).at(2));
    await settle(tester);
    await tester.tap(find.byType(ShadSwitch).at(3));
    await settle(tester);
    expect(switches(), [true, true]);

    await tester.tap(find.text('Log food'));
    await settle(tester);
    await tester.tap(find.text('Second time: 19:30'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, '21');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.text('12:30 and 21:30'), findsOneWidget);

    await tester.tap(find.text('Log weight'));
    await settle(tester);
    await tester.tap(find.text('Day: Monday'));
    await settle(tester);
    await tester.tap(find.text('Friday'));
    await settle(tester);
    expect(find.text('Fridays at 07:00'), findsOneWidget);
  });

  testWidgets('the screen stays on only while a Workout runs and the option is on', (tester) async {
    final calls = <Object?>[];
    const channel = MethodChannel('rep_plate/screen');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
      if (calls.lastOrNull != c.arguments) calls.add(c.arguments);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await open(tester);
    expect(calls, [false]);
    final w = (await tester.runAsync(app.workoutLog.startWorkout))!;
    await settle(tester);
    expect(calls, [false, true]);
    await tester.runAsync(() => app.settings.save(keepScreenOn: false));
    await settle(tester);
    expect(calls, [false, true, false]);
    await tester.runAsync(() => app.settings.save(keepScreenOn: true));
    await settle(tester);
    await tester.runAsync(() => app.workoutLog.finishWorkout(w));
    await settle(tester);
    expect(calls, [false, true, false, true, false]);
  });
}
