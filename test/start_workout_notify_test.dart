import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a query made on a change notice during Start Routine does not fail', () async {
    final app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(app.close);
    final routine = await app.routines.create('Push Day');
    final exercise = (await app.training.exercises()).first;
    await app.routines.addSet(await app.routines.addExercise(routine, exercise.id), reps: 8);

    final queries = <Future<Object?>>[];
    app.addListener(() => queries.add(app.workoutLog.activeWorkout()));
    await app.workoutLog.startWorkout(routineId: routine);

    await Future.wait(queries);
    expect(queries, hasLength(1));
  });
}
