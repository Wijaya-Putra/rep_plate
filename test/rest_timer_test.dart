import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/screens/workout_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

class FakeClock implements Clock {
  FakeClock(this.time);
  DateTime time;
  @override
  DateTime now() => time;
}

class FakeNotifier implements RestNotifier {
  DateTime? scheduled;
  RestEndAlert? alert;
  @override
  Future<void> schedule(DateTime at, {required RestEndAlert alert}) async {
    scheduled = at;
    this.alert = alert;
  }

  @override
  Future<void> cancel() async => scheduled = null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeClock clock;
  late FakeNotifier notifier;
  late AppLayer app;
  late int setId;

  setUp(() async {
    clock = FakeClock(DateTime(2026, 12, 10, 18));
    notifier = FakeNotifier();
    app = AppLayer(AppDatabase(NativeDatabase.memory()), clock: clock, restNotifier: notifier);
    final w = await app.workoutLog.startWorkout();
    final ex = (await app.training.exercises()).first;
    setId = await app.workoutLog.addSet(await app.workoutLog.addExercise(w, ex.id), weightKg: 50, reps: 5);
  });
  tearDown(() => app.close());

  test('ticking a Set starts the rest timer and schedules a notification', () async {
    expect(app.restTimer.remaining, isNull);
    await app.workoutLog.tickSet(setId);
    expect(app.restTimer.remaining, const Duration(seconds: 90));
    expect(notifier.scheduled, DateTime(2026, 12, 10, 18, 1, 30));
    clock.time = clock.time.add(const Duration(seconds: 30));
    expect(app.restTimer.remaining, const Duration(seconds: 60));
    clock.time = clock.time.add(const Duration(minutes: 2));
    expect(app.restTimer.remaining, isNull);
  });

  test('unticking a Set does not start the timer', () async {
    await app.workoutLog.tickSet(setId, done: false);
    expect(notifier.scheduled, isNull);
  });

  test('the user can change the duration, extend and skip', () async {
    await app.settings.save(defaultRest: const Duration(seconds: 120));
    await app.workoutLog.tickSet(setId);
    expect(notifier.scheduled, DateTime(2026, 12, 10, 18, 2));
    await app.restTimer.extend(const Duration(seconds: 30));
    expect(notifier.scheduled, DateTime(2026, 12, 10, 18, 2, 30));
    await app.restTimer.skip();
    expect(app.restTimer.remaining, isNull);
    expect(notifier.scheduled, isNull);
  });

  test('finishing the Workout cancels the timer', () async {
    await app.workoutLog.tickSet(setId);
    final w = (await app.workoutLog.activeWorkout())!;
    await app.workoutLog.finishWorkout(w.id);
    expect(app.restTimer.remaining, isNull);
    expect(notifier.scheduled, isNull);
  });

  testWidgets('the rest text on the Active Workout bar is gone at 0:00', (t) async {
    await t.runAsync(() => app.workoutLog.tickSet(setId));
    await t.pumpWidget(ShadApp(home: ActiveWorkoutBar(app: app)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('rest 1:'), findsOneWidget);
    clock.time = clock.time.add(const Duration(seconds: 90));
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('rest'), findsNothing);
  });
}
