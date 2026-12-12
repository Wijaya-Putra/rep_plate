import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'delete_data_screen.dart';
import 'ui.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _export() async {
    final json = await app.backup.export();
    final day = isoDate(DateTime.now());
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

  Widget _card(IconData icon, bool primary, String title, String body, List<Widget> extra) => AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: primary ? AppColors.primaryTint : AppColors.divider,
                  borderRadius: BorderRadius.circular(AppRadius.input)),
              child: Icon(icon, size: 22, color: primary ? AppColors.primaryDark : AppColors.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.button),
                const SizedBox(height: 4),
                Text(body, style: AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14)),
              ]),
            ),
          ]),
          ...extra,
        ]),
      );

  Future<void> _chooseFolder(BuildContext context) async {
    final path = await FilePicker.getDirectoryPath();
    if (path == null) return;
    await app.autoBackup.setFolder(path);
    final warning = await app.autoBackup.runIfDue();
    if (context.mounted) showToast(context, warning ?? 'Automatic backup folder set.');
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Backup',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(LucideIcons.upload, true, 'Export backup',
              'Saves all your data to one file. Keep it somewhere safe, or use it to move to a new phone.', [
            const SizedBox(height: 14),
            ShadButton(onPressed: _export, height: 48, child: fitLabel(const Text('Export backup'))),
          ]),
          const SizedBox(height: 12),
          _card(LucideIcons.download, false, 'Import backup', 'Restores data from a backup file.', [
            const SizedBox(height: 12),
            Row(spacing: 8, children: [
              const Icon(LucideIcons.triangleAlert, size: 16, color: AppColors.warningInk),
              Expanded(
                child: Text('Import replaces all data on this phone.',
                    style: AppText.label.copyWith(color: AppColors.warningInk)),
              ),
            ]),
            const SizedBox(height: 12),
            ShadButton.outline(
                onPressed: () => _import(context), height: 48, child: fitLabel(const Text('Choose backup file'))),
          ]),
          const SizedBox(height: 12),
          _card(LucideIcons.folder, false, 'Automatic backup',
              'Writes a backup file to a folder once after each Weekly Review.', [
            const SizedBox(height: 12),
            ShadButton.outline(
                onPressed: () => _chooseFolder(context), height: 48, child: fitLabel(const Text('Choose folder'))),
          ]),
          const SizedBox(height: 12),
          AppGroup(children: [
            AppTile(
              title: 'Delete data',
              subtitle: 'Remove all data or just some of it',
              icon: LucideIcons.trash2,
              destructive: true,
              onTap: () => pushScreen<void>(context, DeleteDataScreen(app: app)),
            ),
          ]),
        ],
      ),
    );
  }
}
