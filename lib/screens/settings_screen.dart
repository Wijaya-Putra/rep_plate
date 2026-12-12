import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../format.dart';
import 'about_screen.dart';
import 'ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.app});

  final AppLayer app;

  static const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  Future<void> _pickRest(BuildContext context) async {
    final rest = await pickOne(context, 'Default Rest Timer', [for (final d in restOptions) (d, restLabel(d))]);
    if (rest != null) await app.settings.save(defaultRest: rest);
  }

  Future<void> _pickDay(BuildContext context) async {
    final day = await pickOne(context, 'First day of the week', [for (final (i, d) in _days.indexed) (i + 1, d)]);
    if (day != null) await app.settings.save(weekStartDay: day);
  }

  Widget _switch(String title, bool value, ValueChanged<bool> onChanged) => MergeSemantics(
        child: AppTile(
            title: title, trailing: ShadSwitch(value: value, onChanged: onChanged), onTap: () => onChanged(!value)),
      );

  @override
  Widget build(BuildContext context) => AppPage(
        title: 'Settings',
        body: LiveQuery<AppSettings>(
          listenable: app,
          load: app.settings.read,
          builder: (context, snapshot) {
            final s = snapshot.data;
            if (s == null) return const AppLoading();
            return ListView(padding: const EdgeInsets.all(16), children: [
              const AppSectionLabel('Workout'),
              AppGroup(children: [
                AppTile(
                    title: 'Default Rest Timer', subtitle: restLabel(s.defaultRest), onTap: () => _pickRest(context)),
                _switch('Keep screen on during workouts', s.keepScreenOn, (v) => app.settings.save(keepScreenOn: v)),
                _switch('Vibrate when rest ends', s.vibrateOnRestEnd, (v) => app.settings.save(vibrateOnRestEnd: v)),
              ]),
              const SizedBox(height: 6),
              const AppSectionLabel('Calendar'),
              AppGroup(children: [
                AppTile(
                    title: 'First day of the week',
                    subtitle: _days[s.weekStartDay - 1],
                    onTap: () => _pickDay(context)),
              ]),
              const SizedBox(height: 8),
              AppGroup(children: [
                AppTile(
                    title: 'About Rep & Plate',
                    icon: LucideIcons.book,
                    onTap: () => pushScreen<void>(context, const AboutScreen())),
              ]),
            ]);
          },
        ),
      );
}
