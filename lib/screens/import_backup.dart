import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';

import '../app_layer.dart';
import '../format.dart';
import 'alert_popup.dart';

/// The whole import: pick a file, confirm, restore, then say what is back or why it failed.
/// True when the data was replaced. Works from any screen, also one that goes away when the data changes.
Future<bool> importBackup(BuildContext context, AppLayer app) async {
  // The popups use the navigator, because the calling screen can close when the restored profile arrives.
  final nav = Navigator.of(context, rootNavigator: true);
  while (true) {
    String? why;
    try {
      final file = await FilePicker.pickFile();
      if (file == null || !nav.mounted) return false;
      final json = utf8.decode(await file.readAsBytes());
      final info = app.backup.read(json);
      // A file from before the date was stored has its date in the file name.
      final savedOn =
          info.savedOn ?? DateTime.tryParse(RegExp(r'\d{4}-\d{2}-\d{2}').stringMatch(file.name) ?? '');
      if (!nav.mounted) return false;
      final ok = await showAlertPopup(
        nav.context,
        icon: popupWarning,
        title: 'Replace all data?',
        bold: file.name,
        body: '${savedOn == null ? '' : ' (saved ${longDate(savedOn)})'} will replace everything on this phone. '
            "Export a backup first if you want to keep today's data.",
        confirm: 'Replace with backup',
      );
      if (!ok) return false;
      await app.backup.import(json);
      if (nav.mounted) {
        final counts = joinAnd([
          countOf(info.foodEntries, 'food entry', 'food entries'),
          countOf(info.workouts, 'workout', 'workouts'),
          countOf(info.weightEntries, 'Weight Entry', 'Weight Entries'),
        ]);
        await showAlertPopup(
          nav.context,
          icon: popupDone,
          title: 'Backup restored',
          body: '$counts${savedOn == null ? '' : ' from ${longDate(savedOn)}'} are back.',
          confirm: 'Done',
          cancel: false,
        );
      }
      return true;
    } on BackupException catch (e) {
      why = e.message;
    } catch (_) {
      why = BackupException.damaged;
    }
    if (!nav.mounted) return false;
    final again = await showAlertPopup(
      nav.context,
      icon: popupError,
      title: "Couldn't import this file",
      body: '$why Nothing on this phone was changed.',
      confirm: 'Choose another file',
    );
    if (!again || !nav.mounted) return false;
  }
}
