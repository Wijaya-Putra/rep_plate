import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_layer.dart';
import 'ui.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _export() async {
    final json = await app.backup.export();
    final day = DateTime.now().toIso8601String().substring(0, 10);
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(utf8.encode(json), mimeType: 'application/json')],
      fileNameOverrides: ['rep_plate_backup_$day.json'],
    ));
  }

  Future<void> _import(BuildContext context) async {
    final file = await FilePicker.pickFile();
    if (file == null || !context.mounted) return;
    final ok = await confirmDialog(
      context,
      title: 'Replace all data?',
      body: 'All data on this phone will be replaced with the data in ${file.name}. You cannot undo this.',
      confirm: 'Replace',
    );
    if (!ok || !context.mounted) return;
    try {
      await app.backup.import(utf8.decode(await file.readAsBytes()));
      if (context.mounted) showToast(context, 'Backup imported.');
    } catch (e) {
      if (context.mounted) showToast(context, 'Import failed, nothing changed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Backup',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ShadButton(
            onPressed: _export,
            leading: const Icon(LucideIcons.upload),
            child: const Text('Export backup'),
          ),
          const SizedBox(height: 16),
          ShadButton.outline(
            onPressed: () => _import(context),
            leading: const Icon(LucideIcons.download),
            child: const Text('Import backup'),
          ),
        ],
      ),
    );
  }
}
