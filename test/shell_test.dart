import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/home_screen.dart';
import 'package:rep_plate/screens/onboarding_screen.dart';
import 'package:rep_plate/screens/ui.dart';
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

  /// A phone with a status bar of 48 and a gesture bar of 24, or [left] of camera cut-out in landscape.
  void phone(WidgetTester t, Size size, {double top = 48, double left = 0}) {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.view.padding = t.view.viewPadding = FakeViewPadding(top: top, bottom: 24, left: left);
    addTearDown(t.view.reset);
  }

  Future<AppLayer> openShell(WidgetTester t) async {
    final app = memoryApp();
    addTearDown(() => t.runAsync(app.close));
    await t.runAsync(() => app.saveProfile(profile));
    await t.pumpWidget(RepPlateApp(app: app));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump();
    return app;
  }

  testWidgets('the bottom bar has no empty strip above it: the tabs end where it starts', (t) async {
    phone(t, const Size(800, 914));
    await openShell(t);
    expect(t.getRect(find.byType(HomeBody)).bottom, 914 - 24 - 64);
  });

  testWidgets('status bar icons are dark on the light app and light on the blue splash', (t) async {
    phone(t, const Size(800, 914));
    await t.pumpWidget(ShadApp(home: const SplashScreen(), builder: appBuilder));
    await t.pump();
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    await t.pumpWidget(const SizedBox());
    await openShell(t);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('in landscape the column is in the middle and the cut-out takes no room inside it', (t) async {
    phone(t, const Size(914, 411), top: 24, left: 50);
    await openShell(t);
    final home = t.getRect(find.byType(HomeBody));
    expect((home.left, home.right), (157, 757));
    expect(t.getRect(find.byType(AppHeroCard)).left, 157 + 16);
    expect(t.getRect(find.byType(AppHeroCard)).right, 757 - 16);
  });

  testWidgets('a landscape column that reaches the cut-out starts next to it', (t) async {
    phone(t, const Size(640, 360), top: 24, left: 50);
    await openShell(t);
    final home = t.getRect(find.byType(HomeBody));
    expect((home.left, home.right), (50, 640));
    expect(t.getRect(find.byType(AppHeroCard)).left, 50 + 16);
  });

  testWidgets('a tab keeps its large title after a data change in a pushed screen', (t) async {
    phone(t, const Size(400, 914));
    final app = await openShell(t);
    final back = find.byWidgetPredicate((w) => w is AppIconButton && w.tooltip == 'Back', skipOffstage: false);
    pushScreen<void>(t.element(find.byType(HomeBody)), const AppPage(title: 'Pushed', body: SizedBox()));
    await t.pumpAndSettle();
    expect(back, findsOneWidget);
    await t.runAsync(() => app.review.logWeight(61));
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    Navigator.of(t.element(find.text('Pushed'))).pop();
    await t.pumpAndSettle();
    expect(find.text('Pushed'), findsNothing);
    expect(back, findsNothing);
  });

  testWidgets('the date sheet has no empty row above the first week', (t) async {
    phone(t, const Size(400, 914));
    await t.pumpWidget(ShadApp(
        theme: appTheme(),
        builder: appBuilder,
        home: Builder(
            builder: (c) => AppButton('Pick',
                onPressed: () => pickDate(c,
                    title: 'Date',
                    initial: DateTime(2026, 12, 9),
                    first: DateTime(2020),
                    last: DateTime(2026, 12, 31))))));
    await t.tap(find.text('Pick'));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('1').first).top - t.getRect(find.text('Mo')).bottom, lessThan(40));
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
