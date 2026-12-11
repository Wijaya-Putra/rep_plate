import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_layer.dart';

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
    final messenger = ScaffoldMessenger.of(context);
    final file = await FilePicker.pickFile();
    if (file == null || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace all data?'),
        content: Text('All data on this phone will be replaced with the data in ${file.name}. '
            'You cannot undo this.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Replace')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await app.backup.import(utf8.decode(await file.readAsBytes()));
      messenger.showSnackBar(const SnackBar(content: Text('Backup imported.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Import failed, nothing changed: $e')));
    }
  }

  Future<void> _chooseFolder(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final path = await FilePicker.getDirectoryPath();
    if (path == null) return;
    await app.autoBackup.setFolder(path);
    final warning = await app.autoBackup.runIfDue();
    messenger.showSnackBar(SnackBar(content: Text(warning ?? 'Automatic backup folder set.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: _export,
            icon: const Icon(Icons.upload),
            label: const Text('Export backup'),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _import(context),
            icon: const Icon(Icons.download),
            label: const Text('Import backup'),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _chooseFolder(context),
            icon: const Icon(Icons.folder),
            label: const Text('Automatic backup folder'),
          ),
        ],
      ),
    );
  }
}
