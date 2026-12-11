import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/scan_review_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  setUp(() => app = AppLayer(AppDatabase(NativeDatabase.memory())));
  tearDown(() => app.close());

  testWidgets('review highlights a hard-to-read value and fills the Food form', (t) async {
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final scan = parseLabelText('Serving size 25 g\nEnergy 120 kcal\nProtein 2 g\nFat 5 g');
    await t.pumpWidget(ShadApp(home: ScanReviewScreen(app: app, scan: scan)));
    expect(find.text('Carbs · check this'), findsOneWidget);
    await t.tap(find.text('Use these numbers'));
    await t.pumpAndSettle();
    // Food form opens with per-100 g values (120 kcal per 25 g = 480).
    expect(find.text('480'), findsOneWidget);
  });
}
