import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_layer.dart';
import '../design.dart';
import '../format.dart';
import 'delete_data_screen.dart';
import 'import_backup.dart';
import 'ui.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _export(BuildContext context) async {
    final bytes = utf8.encode(await app.backup.export());
    var name = 'rep-plate-${isoDate(DateTime.now())}.json';
    final Uri? uri;
    try {
      uri = await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json');
    } catch (e) {
      if (context.mounted) showToast(context, "Couldn't save the backup: $e");
      return;
    }
    if (uri == null || !context.mounted) return;
    // The user or Android can change the name. Some Android locations give only a number, not a name.
    final saved = uri.pathSegments.lastOrNull?.split(RegExp('[/:]')).last ?? '';
    if (saved.endsWith('.json')) name = saved;
    await showExportDone(context, name, bytes, inDownloads: uri.toString().toLowerCase().contains('download'));
  }

  Future<void> _import(BuildContext context) async {
    final nav = Navigator.of(context);
    if (await importBackup(context, app) && nav.mounted) nav.popUntil((r) => r.isFirst);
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
            ShadButton(onPressed: () => _export(context), height: 48, child: fitLabel(const Text('Export backup'))),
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

/// "1.2 MB", "340 KB".
String _size(int bytes) =>
    bytes < 1000000 ? '${(bytes / 1000).ceil()} KB' : '${(bytes / 1000000).toStringAsFixed(1)} MB';

/// Says that the backup is saved and offers to share it.
Future<void> showExportDone(BuildContext context, String name, Uint8List bytes, {required bool inDownloads}) =>
    showAppSheet<void>(
      context,
      (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Backup saved', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(14)),
          child: Row(spacing: 12, children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.successTint, borderRadius: BorderRadius.circular(10)),
              child: const Icon(LucideIcons.check, size: 22, color: AppColors.success),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                Text(name, style: AppText.cardTitle.copyWith(color: AppColors.ink)),
                Text('${_size(bytes.length)} · saved${inDownloads ? ' to Downloads' : ''}', style: AppText.bodySmall),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        AppButton(
          'Share file',
          icon: LucideIcons.upload,
          onPressed: () => SharePlus.instance.share(ShareParams(
            files: [XFile.fromData(bytes, mimeType: 'application/json')],
            fileNameOverrides: [name],
          )),
        ),
        const SizedBox(height: 14),
        ShadButton.ghost(
            foregroundColor: AppColors.ink, onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ]),
    );
