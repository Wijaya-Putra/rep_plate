import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/home_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const profile = Profile(sex: Sex.female, ageYears: 25, heightCm: 165, weightKg: 60.5,
    activity: ActivityLevel.active, goal: Goal.gain, rateKgPerWeek: 0.25);

AppLayer memoryApp() => AppLayer(AppDatabase(NativeDatabase.memory()));

void main() {
  activeBarTests();
  test('profile is read once, and a save or restore refreshes it', () async {
    final app = memoryApp();
    addTearDown(app.close);
    expect(identical(app.profile(), app.profile()), isTrue);
    expect(await app.profile(), isNull);

    await app.saveProfile(profile);
    expect(await app.profile(), profile);

    final other = memoryApp();
    addTearDown(other.close);
    await other.backup.import(await app.backup.export());
    expect(await other.profile(), profile);
  });

  test('profileChanges fires on save and restore only', () async {
    final app = memoryApp();
    addTearDown(app.close);
    var fired = 0;
    app.profileChanges.addListener(() => fired++);
    await app.review.logWeight(60, date: DateTime(2026, 12, 10));
    expect(fired, 0);
    await app.saveProfile(profile);
    expect(fired, 1);
  });

  testWidgets('4 tabs switch and each keeps its state', (tester) async {
    final app = memoryApp();
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(RepPlateApp(app: app));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    for (final label in ['Home', 'Food', 'Workout', 'Profile']) {
      expect(find.text(label), findsOneWidget);
    }
    final home = tester.element(find.byType(HomeBody));
    await tester.tap(find.text('Workout'));
    await tester.pump();
    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(tester.element(find.byType(HomeBody)), same(home));
    expect(find.byType(WorkoutTab, skipOffstage: false), findsOneWidget);
  });

  // Spike (#54): shadcn_ui tabs and date picker build inside the app theme.
  testWidgets('shadcn tabs and date picker build', (tester) async {
    await tester.pumpWidget(ShadApp(
      home: Column(children: [
        ShadTabs<String>(value: 'a', tabs: const [
          ShadTab(value: 'a', content: Text('A body'), child: Text('A')),
          ShadTab(value: 'b', content: Text('B body'), child: Text('B')),
        ]),
        const ShadDatePicker(),
      ]),
    ));
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('B body'), findsOneWidget);
    await tester.tap(find.byType(ShadDatePicker));
    await tester.pumpAndSettle();
    expect(find.byType(ShadCalendar), findsOneWidget);
  });
}

void activeBarTests() {
  testWidgets('bar shows while a Workout runs, reopens it, and goes on finish', (tester) async {
    final app = memoryApp();
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(RepPlateApp(app: app));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(find.byKey(const Key('active-workout-bar')), findsNothing);

    await tester.runAsync(app.workoutLog.startWorkout);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    final bar = find.byKey(const Key('active-workout-bar'));
    expect(bar, findsOneWidget);
    // The bar sits above the tab bar.
    expect(tester.getBottomLeft(bar).dy, lessThanOrEqualTo(tester.getTopLeft(find.text('Home')).dy));

    await tester.tap(bar);
    await tester.pumpAndSettle();
    expect(find.text('Finish'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    expect(find.byKey(const Key('active-workout-bar')), findsNothing);
  });
}
