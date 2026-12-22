import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/app_layer.dart';
import 'package:rep_plate/database.dart';
import 'package:rep_plate/design.dart';
import 'package:rep_plate/screens/about_screen.dart';
import 'package:rep_plate/screens/backup_screen.dart';
import 'package:rep_plate/screens/delete_data_screen.dart';
import 'package:rep_plate/screens/meal_slots_screen.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:share_plus/share_plus.dart' show XFile;

import 'shell_test.dart' show profile;

final class _File extends PlatformFile {
  _File(this.name, String content) : _bytes = utf8.encode(content);

  @override
  final String name;
  final Uint8List _bytes;

  @override
  Uri get uri => Uri.parse('content://x/1');
  @override
  XFile get xFile => XFile.fromData(_bytes);
  @override
  int? lengthSync() => _bytes.length;
  @override
  Future<int?> length() async => _bytes.length;
  @override
  Future<Uint8List> readAsBytes() async => _bytes;
  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_bytes);
}

/// The system file popups: gives [picks] one by one and keeps what the app saves.
class _Picker extends FilePickerPlatform {
  _Picker([this.picks = const []]);

  final List<PlatformFile> picks;
  int picked = 0;
  String? savedAs;
  Uint8List? savedBytes;
  Uri? saveResult = Uri.parse('content://com.android.providers.downloads.documents/document/msf%3A12');

  @override
  Future<PlatformFile?> pickFile(
          {String? dialogTitle, String? initialDirectory, FileType type = FileType.any, List<String>? allowedExtensions,
          Function(FilePickerStatus)? onFileLoading, int compressionQuality = 0,
          AndroidOptions androidOptions = const AndroidOptions(), DarwinOptions darwinOptions = const DarwinOptions(),
          WindowsOptions windowsOptions = const WindowsOptions(), LinuxOptions linuxOptions = const LinuxOptions(),
          WebOptions webOptions = const WebOptions()}) async =>
      picked < picks.length ? picks[picked++] : null;

  @override
  Future<Uri?> saveFile(
      {required String fileName, required Uint8List bytes, required String mimeType, String? dialogTitle,
      String? initialDirectory, List<String>? allowedExtensions, Function(FilePickerStatus)? onFileSaving,
      DarwinOptions darwinOptions = const DarwinOptions(), WindowsOptions windowsOptions = const WindowsOptions(),
      LinuxOptions linuxOptions = const LinuxOptions(), WebOptions webOptions = const WebOptions()}) async {
    savedAs = fileName;
    savedBytes = bytes;
    return saveResult;
  }
}

class _Clock implements Clock {
  @override
  DateTime now() => DateTime(2026, 12, 1, 9);
}

void main() {
  late AppLayer app;

  /// Lets the database work finish, then draws the result.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> open(WidgetTester tester, Widget Function() screen, {Future<void> Function()? fill}) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app = AppLayer(AppDatabase(NativeDatabase.memory()));
    addTearDown(() => tester.runAsync(app.close));
    await tester.runAsync(() async {
      await app.saveProfile(profile);
      await fill?.call();
    });
    await tester.pumpWidget(ShadApp(theme: appTheme(), builder: appBuilder, home: screen()));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await settle(tester);
  }

  void usePicker(_Picker p) {
    final old = FilePickerPlatform.instance;
    FilePickerPlatform.instance = p;
    addTearDown(() => FilePickerPlatform.instance = old);
  }

  Future<String> backupOf(WidgetTester tester, Future<void> Function(AppLayer) fill) async =>
      (await tester.runAsync(() async {
        final other = AppLayer(AppDatabase(NativeDatabase.memory()), clock: _Clock());
        await other.saveProfile(profile);
        await fill(other);
        final json = await other.backup.export();
        await other.close();
        return json;
      }))!;

  Future<void> logFood(AppLayer app, String slot, {required List<DateTime> at}) async {
    final rice = await app.nutrition.addFood('Nasi', FoodSource.label, {Nutrient.energyKcal: 180});
    final id = (await app.foodLog.mealSlots()).firstWhere((s) => s.name == slot).id;
    for (final t in at) {
      await app.foodLog.log(rice, grams: 100, at: t, slot: id);
    }
  }

  group('Import', () {
    testWidgets('shows the file name and date, replaces the data, then shows the restored counts', (tester) async {
      final json = await backupOf(tester, (other) async {
        await other.review.logWeight(70, date: DateTime(2026, 11, 1));
        await logFood(other, 'Lunch', at: [DateTime(2026, 11, 2), DateTime(2026, 11, 3)]);
      });
      usePicker(_Picker([_File('mine.json', json)]));
      await open(tester, () => BackupScreen(app: app), fill: () => app.review.logWeight(99, date: DateTime(2020)));
      await tap(tester, find.text('Choose backup file'));
      expect(find.text('Replace all data?'), findsOneWidget);
      expect(find.textContaining('mine.json (saved 1 Dec 2026) will replace everything on this phone.'), findsOneWidget);
      expect((await tester.runAsync(app.review.weightEntries))!.single.kg, 99);

      await tap(tester, find.text('Replace with backup'));
      expect(find.text('Backup restored'), findsOneWidget);
      expect(find.text('2 food entries, 0 workouts and 1 Weight Entry from 1 Dec 2026 are back.'), findsOneWidget);
      expect((await tester.runAsync(app.review.weightEntries))!.single.kg, 70);
      await tap(tester, find.text('Done'));
      expect(find.text('Backup restored'), findsNothing);
    });

    testWidgets('Cancel changes nothing; an old file shows the date from its name', (tester) async {
      final old = jsonDecode(await backupOf(tester, (_) async {})) as Map<String, dynamic>..remove('savedOn');
      usePicker(_Picker([_File('rep_plate_backup_2026-11-30.json', jsonEncode(old))]));
      await open(tester, () => BackupScreen(app: app), fill: () => app.review.logWeight(99, date: DateTime(2020)));
      await tap(tester, find.text('Choose backup file'));
      expect(find.textContaining('(saved 30 Nov 2026)'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect((await tester.runAsync(app.review.weightEntries))!.single.kg, 99);
    });

    testWidgets('a bad file changes nothing and the user can choose another file', (tester) async {
      final json = await backupOf(tester, (_) async {});
      final picker = _Picker([_File('photo.jpg', 'not a backup'), _File('good.json', json)]);
      usePicker(picker);
      await open(tester, () => BackupScreen(app: app), fill: () => app.review.logWeight(99, date: DateTime(2020)));
      await tap(tester, find.text('Choose backup file'));
      expect(find.text("Couldn't import this file"), findsOneWidget);
      expect(
          find.text("It isn't a Rep & Plate backup, or it's damaged. Nothing on this phone was changed."), findsOneWidget);
      expect((await tester.runAsync(app.review.weightEntries))!.single.kg, 99);
      await tap(tester, find.text('Choose another file'));
      expect(find.textContaining('good.json'), findsOneWidget);
    });
  });

  group('Export', () {
    testWidgets('saves the file, then shows its name, size and Share file', (tester) async {
      final picker = _Picker();
      usePicker(picker);
      await open(tester, () => BackupScreen(app: app));
      await tap(tester, find.text('Export backup').last);
      expect(find.text('Backup saved'), findsOneWidget);
      expect(picker.savedAs, matches(r'^rep-plate-\d{4}-\d{2}-\d{2}\.json$'));
      expect(find.text(picker.savedAs!), findsOneWidget);
      expect(find.textContaining(RegExp(r'^\d+ KB · saved to Downloads$')), findsOneWidget);
      expect(find.text('Share file'), findsOneWidget);
      expect(app.backup.read(utf8.decode(picker.savedBytes!)).weightEntries, 0);
      await tap(tester, find.text('Done'));
      expect(find.text('Backup saved'), findsNothing);
    });

    testWidgets('a renamed file in another folder shows its own name', (tester) async {
      usePicker(_Picker()
        ..saveResult = Uri.parse(
            'content://com.android.externalstorage.documents/document/primary%3ADocuments%2Fmine.json'));
      await open(tester, () => BackupScreen(app: app));
      await tap(tester, find.text('Export backup').last);
      expect(find.text('mine.json'), findsOneWidget);
      expect(find.textContaining('Downloads'), findsNothing);
    });

    testWidgets('a cancelled save shows nothing', (tester) async {
      usePicker(_Picker()..saveResult = null);
      await open(tester, () => BackupScreen(app: app));
      await tap(tester, find.text('Export backup').last);
      expect(find.text('Backup saved'), findsNothing);
    });

    testWidgets('automatic backup stays on the screen', (tester) async {
      await open(tester, () => BackupScreen(app: app));
      expect(find.text('Automatic backup'), findsOneWidget);
    });
  });

  group('Delete selected', () {
    /// How a button shows that it is off.
    double opacity(WidgetTester tester, String label) => tester
        .widget<Opacity>(find.ancestor(of: find.text(label), matching: find.byType(Opacity)).first)
        .opacity;

    testWidgets('its buttons look disabled until there is something to delete', (tester) async {
      await open(tester, () => DeleteDataScreen(app: app));
      expect(opacity(tester, 'Delete selected'), 0.5);
      await tap(tester, find.text('Workouts'));
      expect(opacity(tester, 'Delete selected'), 1);

      await tap(tester, find.text('Delete all data…'));
      expect(opacity(tester, 'Delete everything'), 0.5);
      await tester.enterText(find.byType(EditableText).last, 'DELETE');
      await tester.pumpAndSettle();
      expect(opacity(tester, 'Delete everything'), 1);
    });

    testWidgets('says how many food entries go and what stays', (tester) async {
      await open(tester, () => DeleteDataScreen(app: app),
          fill: () => logFood(app, 'Lunch', at: [DateTime(2026, 11, 2), DateTime(2026, 11, 3)]));
      await tap(tester, find.text('Food entries'));
      await tap(tester, find.text('Delete selected'));
      expect(find.text('Delete 2 food entries and skips?'), findsOneWidget);
      expect(
          find.text("All food entries and skips. Workouts, weight, routines and your own foods stay. This can't be undone."),
          findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 11, 2))), hasLength(1));

      await tap(tester, find.text('Delete selected'));
      await tap(tester, find.text('Delete 2 records'));
      expect(await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 11, 2))), isEmpty);
      expect(await tester.runAsync(app.nutrition.foods), hasLength(1));
    });

    testWidgets('a date range and more categories show in the text', (tester) async {
      await open(tester, () => const SizedBox());
      final range = (from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 30));
      final context = tester.element(find.byType(SizedBox).first);
      showDeleteSelected(context, {DeleteCategory.foodEntries: 46}, range);
      await settle(tester);
      expect(find.textContaining('All food entries and skips from 1 Nov to 30 Nov 2026. '), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      showDeleteSelected(
          context, {DeleteCategory.routines: 3, DeleteCategory.workouts: 1, DeleteCategory.foodEntries: 46}, range);
      await settle(tester);
      expect(find.text('Delete 50 records?'), findsOneWidget);
      expect(
          find.text('46 food entries and skips and 1 workout from 1 Nov to 30 Nov 2026, and 3 routines. '
              "Weight and your own foods stay. This can't be undone."),
          findsOneWidget);
    });

    testWidgets('nothing to delete gives a message, not a popup', (tester) async {
      await open(tester, () => DeleteDataScreen(app: app));
      await tester.tap(find.text('Workouts'));
      await tester.pump();
      await tester.tap(find.text('Delete selected'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('There is nothing to delete.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });
  });

  group('Meal Slots', () {
    Future<List<String>> names(WidgetTester tester) async =>
        [for (final s in (await tester.runAsync(app.foodLog.mealSlots))!) s.name];

    testWidgets('rename with the popup', (tester) async {
      await open(tester, () => MealSlotsScreen(app: app));
      await tap(tester, find.byIcon(LucideIcons.pencil).last);
      expect(find.text('Rename Meal Slot'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Afternoon snack');
      await tap(tester, find.text('Save'));
      expect(await names(tester), ['Breakfast', 'Lunch', 'Dinner', 'Afternoon snack']);
    });

    testWidgets('a name that another Meal Slot has is refused, for a new one and for a rename', (tester) async {
      await open(tester, () => MealSlotsScreen(app: app));
      final message = find.text('You already have a Meal Slot with this name.');
      await tap(tester, find.text('Add Meal Slot'));
      await tester.enterText(find.byType(EditableText), ' lunch ');
      await tap(tester, find.text('Save'));
      expect(message, findsOneWidget);
      await tap(tester, find.text('Cancel'));

      await tap(tester, find.byIcon(LucideIcons.pencil).last);
      await tester.enterText(find.byType(EditableText), 'LUNCH');
      await tap(tester, find.text('Save'));
      expect(message, findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'snack'); // its own name
      await tap(tester, find.text('Save'));
      expect(message, findsNothing);
      expect(await names(tester), ['Breakfast', 'Lunch', 'Dinner', 'snack']);
    });

    testWidgets('remove moves the entries to the chosen slot', (tester) async {
      await open(tester, () => MealSlotsScreen(app: app),
          fill: () => logFood(app, 'Snack', at: [DateTime(2026, 11, 2), DateTime(2026, 11, 3)]));
      await tap(tester, find.byIcon(LucideIcons.trash2).last);
      expect(find.text('Remove Snack?'), findsOneWidget);
      expect(find.text('Snack has 2 food entries. Move them to:'), findsOneWidget);
      final slots = (await tester.runAsync(app.foodLog.mealSlots))!;
      expect(find.byKey(ValueKey('sheet-check-${slots[2].id}')), findsOneWidget); // the slot before it
      await tap(tester, find.text('Lunch').last);
      expect(find.byKey(ValueKey('sheet-check-${slots[1].id}')), findsOneWidget);
      expect(find.byKey(ValueKey('sheet-check-${slots[2].id}')), findsNothing);
      await tap(tester, find.text('Remove and move entries'));
      expect(await names(tester), ['Breakfast', 'Lunch', 'Dinner']);
      final entry = (await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 11, 2))))!.single;
      expect(entry.slotId, (await tester.runAsync(app.foodLog.mealSlots))![1].id);
    });

    testWidgets('remove suggests the slot before it; an empty slot only asks', (tester) async {
      await open(tester, () => MealSlotsScreen(app: app),
          fill: () => logFood(app, 'Snack', at: [DateTime(2026, 11, 2)]));
      await tap(tester, find.byIcon(LucideIcons.trash2).last);
      await tap(tester, find.text('Remove and move entries'));
      final entry = (await tester.runAsync(() => app.foodLog.entries(DateTime(2026, 11, 2))))!.single;
      expect(entry.slotId, (await tester.runAsync(app.foodLog.mealSlots))!.last.id);

      await tap(tester, find.byIcon(LucideIcons.trash2).first);
      expect(find.text('Breakfast has no food entries.'), findsOneWidget);
      await tap(tester, find.text('Cancel'));
      expect(await names(tester), ['Breakfast', 'Lunch', 'Dinner']);
      await tap(tester, find.byIcon(LucideIcons.trash2).first);
      await tap(tester, find.text('Remove'));
      expect(await names(tester), ['Lunch', 'Dinner']);
    });
  });

  testWidgets('About shows the version, credits and licenses', (tester) async {
    LicenseRegistry.addLicense(
        () => Stream.value(const LicenseEntryWithLineBreaks(['aaa_package'], 'Some license text')));
    await open(tester, () => const AboutScreen());
    expect(File('pubspec.yaml').readAsStringSync(), contains('\nversion: $appVersion+'));
    expect(find.text('Version $appVersion'), findsOneWidget);
    expect(find.textContaining('free-exercise-db'), findsOneWidget);
    expect(find.textContaining('Open Food Facts'), findsOneWidget);
    await tap(tester, find.text('Open-source licenses'));
    await tap(tester, find.text('aaa_package'));
    expect(find.text('Some license text'), findsOneWidget);
  });
}
