import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/main.dart';
import 'package:rep_plate/screens/home_screen.dart';
import 'package:rep_plate/screens/onboarding_screen.dart';
import 'package:rep_plate/screens/ui.dart';

import 'shell_test.dart' show profile;

/// A 1 x 1 PNG.
const _png = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

class _Images extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({required ImageSource source, ImagePickerOptions options = const ImagePickerOptions()}) async =>
      XFile.fromData(base64Decode(_png));
}

final class _Backup extends PlatformFile {
  _Backup(this.content);

  final String content;

  @override
  String get name => 'rep-plate-2026-12-01.json';
  @override
  Uri get uri => Uri.parse('content://x/1');
  @override
  XFile get xFile => XFile.fromData(utf8.encode(content));
  @override
  int? lengthSync() => content.length;
  @override
  Future<int?> length() async => content.length;
  @override
  Future<Uint8List> readAsBytes() async => utf8.encode(content);
  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(utf8.encode(content));
}

class _Files extends FilePickerPlatform {
  _Files(this.file);

  final PlatformFile file;

  @override
  Future<PlatformFile?> pickFile(
          {String? dialogTitle, String? initialDirectory, FileType type = FileType.any, List<String>? allowedExtensions,
          Function(FilePickerStatus)? onFileLoading, int compressionQuality = 0,
          AndroidOptions androidOptions = const AndroidOptions(), DarwinOptions darwinOptions = const DarwinOptions(),
          WindowsOptions windowsOptions = const WindowsOptions(), LinuxOptions linuxOptions = const LinuxOptions(),
          WebOptions webOptions = const WebOptions()}) async =>
      file;
}

AppLayer _memory() => AppLayer(AppDatabase(NativeDatabase.memory()));

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await tester.pumpAndSettle();
    }
  }

  Future<AppLayer> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = _memory();
    addTearDown(() => tester.runAsync(app.close));
    await tester.pumpWidget(RepPlateApp(app: app));
    return app;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await settle(tester);
  }

  /// Types into the input under the label [label].
  Future<void> type(WidgetTester tester, String label, String value) async {
    final field = find.ancestor(of: find.text(label), matching: find.byType(Column)).first;
    await tester.enterText(find.descendant(of: field, matching: find.byType(EditableText)), value);
    await tester.pump();
  }

  testWidgets('a new user goes through the splash, welcome and two setup steps to a first-day Home', (tester) async {
    final app = await start(tester);
    expect(find.byType(SplashScreen), findsOneWidget);
    await settle(tester);
    expect(find.text('I have a backup file'), findsOneWidget);

    await tap(tester, 'Get started');
    expect(find.text('About you'), findsOneWidget);
    await tap(tester, 'Next');
    expect(find.text('About you'), findsOneWidget, reason: 'age, height and weight are required');

    await type(tester, 'Your name', ' Putra ');
    await type(tester, 'Age', '30');
    await type(tester, 'Height', '180');
    await type(tester, 'Weight', '80');
    await tap(tester, 'Next');

    expect(find.text("What's your Goal?"), findsOneWidget);
    // BMR 1780 x 1.55 = 2759, minus 0.5 kg per week (550).
    expect(find.textContaining('2,209', findRichText: true), findsOneWidget);
    expect(find.textContaining('Protein 160 g'), findsOneWidget);
    await tap(tester, '0.25 kg');
    expect(find.textContaining('2,484', findRichText: true), findsOneWidget);
    await tap(tester, 'Maintain');
    expect(find.text('Rate'), findsNothing);
    await tap(tester, 'Lose');

    await tap(tester, 'Start tracking');
    expect(find.text('Welcome, Putra'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Log your first meal'), findsOneWidget);
    final saved = (await tester.runAsync(app.profile))!;
    expect((saved.name, saved.photoBase64, saved.ageYears, saved.rateKgPerWeek), ('Putra', null, 30, 0.25));
  });

  testWidgets('a user with a profile does not see setup', (tester) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = _memory();
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(RepPlateApp(app: app));
    await settle(tester);
    expect(find.text('I have a backup file'), findsNothing);
    expect(find.byType(HomeBody), findsOneWidget);
  });

  testWidgets('"I have a backup file" restores without setup', (tester) async {
    final json = (await tester.runAsync(() async {
      final other = _memory();
      await other.saveProfile(profile);
      final json = await other.backup.export();
      await other.close();
      return json;
    }))!;
    final old = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _Files(_Backup(json));
    addTearDown(() => FilePickerPlatform.instance = old);
    final app = await start(tester);
    await settle(tester);

    await tap(tester, 'I have a backup file');
    await tap(tester, 'Replace with backup');
    await tap(tester, 'Done');
    expect(find.byType(HomeBody), findsOneWidget);
    expect(await tester.runAsync(app.profile), profile);
  });

  testWidgets('Profile and Goal adds and removes the photo and edits the name', (tester) async {
    final old = ImagePickerPlatform.instance;
    ImagePickerPlatform.instance = _Images();
    addTearDown(() => ImagePickerPlatform.instance = old);
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = _memory();
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() => app.saveProfile(profile));
    await tester.pumpWidget(RepPlateApp(app: app));
    await settle(tester);
    await tap(tester, 'Profile');
    expect(find.text('Your profile'), findsOneWidget);
    await tap(tester, 'Profile and Goal');

    await tap(tester, 'Add photo');
    await type(tester, 'Name', 'Putra');
    await tap(tester, 'Save');
    expect(find.text('Putra'), findsOneWidget);
    expect((await tester.runAsync(app.profile))!.photoBase64, _png);

    await tap(tester, 'Profile and Goal');
    await tester.tap(find.bySemanticsLabel('Change photo'));
    await settle(tester);
    await tap(tester, 'Remove photo');
    await tap(tester, 'Save');
    expect((await tester.runAsync(app.profile))!.photoBase64, isNull);
    expect(find.byType(AppPage), findsWidgets);
  });

  group('name and photo', () {
    const named = Profile(sex: Sex.male, ageYears: 30, heightCm: 180, weightKg: 80,
        activity: ActivityLevel.moderate, goal: Goal.lose, rateKgPerWeek: 0.5, name: 'Putra', photoBase64: _png);

    test('are in a backup, and stay after Delete data', () async {
      final app = _memory(), other = _memory();
      addTearDown(app.close);
      addTearDown(other.close);
      await app.saveProfile(named);
      await other.backup.import(await app.backup.export());
      expect(await other.profile(), named);
      await other.dataDeletion.deleteAll();
      expect(await other.profile(), named);
    });

    test('a backup from before they existed still imports', () async {
      final app = _memory();
      addTearDown(app.close);
      await app.saveProfile(named);
      final backup = jsonDecode(await app.backup.export()) as Map<String, dynamic>;
      ((backup['tables'] as Map)['profiles'] as List).first
        ..remove('name')
        ..remove('photo_base64');
      await app.backup.import(jsonEncode(backup));
      final restored = (await app.profile())!;
      expect((restored.ageYears, restored.name, restored.photoBase64), (30, null, null));
    });
  });
}
