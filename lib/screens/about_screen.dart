import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../design.dart';
import 'app_logo.dart';
import 'ui.dart';

/// Same as `version` in pubspec.yaml; a test checks it.
const appVersion = '0.1.0';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final small = AppText.bodySmall.copyWith(fontSize: 14, height: 20 / 14);
    Widget line(List<(String, bool)> parts) => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text.rich(TextSpan(style: small, children: [
            for (final (text, strong) in parts)
              TextSpan(
                  text: text,
                  style: strong ? const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600) : null),
          ])),
        );
    return AppPage(
      title: 'About',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const SizedBox(height: 12),
        const Center(child: AppLogo()),
        const SizedBox(height: 8),
        const Text('Rep & Plate',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 8),
        Text('Version $appVersion', textAlign: TextAlign.center, style: small),
        const SizedBox(height: 14),
        AppGroup(children: [
          line(const [
            ('Your data stays on this phone.', true),
            (' No account, no cloud. Use Backup to keep a copy.', false),
          ]),
        ]),
        const SizedBox(height: 14),
        const Text('Credits', style: AppText.label),
        const SizedBox(height: 10),
        AppGroup(children: [
          line(const [('Exercises and images: ', false), ('free-exercise-db', true), (' by yuhonas', false)]),
          // The Open Database License requires this credit.
          line(const [
            ('Barcode data: ', false),
            ('Open Food Facts', true),
            (' (openfoodfacts.org), Open Database License (ODbL)', false),
          ]),
          line(const [('Built with Flutter, shadcn_ui and fl_chart', false)]),
        ]),
        const SizedBox(height: 10),
        AppGroup(children: [
          AppTile(title: 'Open-source licenses', onTap: () => pushScreen<void>(context, const LicensesScreen())),
        ]),
      ]),
    );
  }
}

/// Every package in the app; a tap opens its license texts.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  late final _licenses = _load();

  static Future<List<(String, List<String>)>> _load() async {
    final byPackage = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry.paragraphs.map((p) => p.text).join('\n\n');
      for (final package in entry.packages) {
        (byPackage[package] ??= []).add(text);
      }
    }
    return [for (final e in byPackage.entries) (e.key, e.value)]
      ..sort((a, b) => a.$1.toLowerCase().compareTo(b.$1.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Open-source licenses',
        body: FutureBuilder(
          future: _licenses,
          builder: (context, snapshot) {
            final licenses = snapshot.data;
            if (licenses == null) return const AppLoading();
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: licenses.length,
              itemBuilder: (context, i) {
                final (package, texts) = licenses[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppGroup(children: [
                    AppTile(
                      title: package,
                      onTap: () => pushScreen<void>(
                        context,
                        AppPage(
                          title: package,
                          body: ListView(padding: const EdgeInsets.all(16), children: [
                            for (final text in texts)
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: Text(text, style: AppText.bodySmall)),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                );
              },
            );
          },
        ),
      );
}
