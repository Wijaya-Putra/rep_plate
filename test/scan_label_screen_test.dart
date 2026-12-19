import 'package:drift/native.dart';
import 'package:flutter/material.dart' show MaterialPageRoute, TextButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/screens/food_form_screen.dart';
import 'package:rep_plate/screens/label_prompt_screen.dart';
import 'package:rep_plate/screens/scan_label_screen.dart';
import 'package:rep_plate/screens/scan_review_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  late AppLayer app;
  // What the phone answers: the camera permission, the photo and the text read from it.
  late bool allowed;
  late String labelText;
  late Object? cameraError;
  late int photos;

  setUp(() {
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    allowed = true;
    labelText = '';
    cameraError = null;
    photos = 0;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('rep_plate/screen'), (_) async => allowed);
    messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/image_picker'), (c) async {
      if (c.method != 'pickImage') return null;
      if (cameraError != null) throw cameraError!;
      photos++;
      return 'label.jpg';
    });
    messenger.setMockMethodCallHandler(const MethodChannel('google_mlkit_text_recognizer'),
        (c) async => c.method == 'vision#startTextRecognizer' ? {'text': labelText, 'blocks': []} : null);
  });
  tearDown(() => app.close());

  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(ShadApp(home: ScanLabelScreen(app: app)));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('without permission an explanation comes before the camera popup', (t) async {
    allowed = false;
    await open(t);
    expect(find.text('Allow the camera to scan labels'), findsOneWidget);
    expect(find.text("Rep & Plate reads the nutrition table from the photo on this phone. Photos aren't saved or sent anywhere."),
        findsOneWidget);
    expect(photos, 0);

    labelText = 'Energy 90 kcal';
    await tap(t, find.text('Allow camera'));
    expect(photos, 1);
    expect(find.byType(ScanReviewScreen), findsOneWidget);
  });

  testWidgets('the explanation offers manual entry', (t) async {
    allowed = false;
    await open(t);
    await tap(t, find.text('Type it in instead'));
    expect(find.byType(FoodFormScreen), findsOneWidget);
    expect(photos, 0);
  });

  testWidgets('with permission the camera opens at once, with no static screen or Allow button', (t) async {
    labelText = 'Energy 90 kcal';
    await open(t);
    expect(photos, 1);
    expect(find.text('Allow camera'), findsNothing);
    expect(find.bySemanticsLabel('Take photo'), findsNothing);
    expect(find.byType(ScanReviewScreen), findsOneWidget);
  });

  testWidgets('an unreadable photo shows the sheet with tips, Try again and Type it in', (t) async {
    labelText = 'Best before 2027';
    await open(t);
    expect(photos, 1);
    expect(find.text("Couldn't read the label"), findsOneWidget);
    expect(find.textContaining('Get the whole nutrition table in the frame'), findsOneWidget);
    expect(find.textContaining('Move away from glare or shadows'), findsOneWidget);
    expect(find.textContaining('Hold still until it focuses'), findsOneWidget);

    await tap(t, find.text('Try again'));
    expect(photos, 2);

    await tap(t, find.text('Use the AI Prompt instead'));
    expect(find.byType(LabelPromptScreen), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Back'));
    await tap(t, find.text('Type it in'));
    expect(find.byType(FoodFormScreen), findsOneWidget);
  });

  testWidgets('Retake on Check label returns to the camera', (t) async {
    labelText = 'Energy 90 kcal';
    await open(t);
    expect(photos, 1);
    await tap(t, find.text('Retake'));
    expect(photos, 2);
    expect(find.byType(ScanReviewScreen), findsOneWidget);
  });

  testWidgets('Back on Check label leaves the scan flow', (t) async {
    labelText = 'Energy 90 kcal';
    await t.pumpWidget(ShadApp(home: Builder(builder: (c) => TextButton(onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => ScanLabelScreen(app: app))), child: const Text('Food form')))));
    await tap(t, find.text('Food form'));
    expect(find.byType(ScanReviewScreen), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Back'));
    expect(find.byType(ScanReviewScreen), findsNothing);
    expect(find.byType(ScanLabelScreen), findsNothing);
    expect(find.text('Food form'), findsOneWidget);
  });

  testWidgets('a denied camera shows the permission screen', (t) async {
    cameraError = PlatformException(code: 'camera_access_denied');
    await open(t);
    expect(find.text('Allow the camera to scan labels'), findsOneWidget);
  });
}
