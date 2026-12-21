import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../app_layer.dart';
import '../format.dart';
import '../eating_window/fasting.dart';
import 'about_screen.dart';
import 'eating_window_screen.dart';
import 'exercise_options.dart';
import 'format_home.dart';
import 'sheets.dart';
import 'ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.app});

  final AppLayer app;

  Future<void> _pickRest(BuildContext context) async {
    final current = (await app.settings.read()).defaultRest;
    if (!context.mounted) return;
    final rest = await pickRestTime(context, 'Default', current);
    if (rest != null) await app.settings.save(defaultRest: rest);
  }

  Future<void> _pickAlert(BuildContext context, RestEndAlert current) async {
    final alert = await showOptionSheet<RestEndAlert>(context,
        title: 'Rest end alert',
        options: [for (final a in RestEndAlert.values) (a, a.label)],
        selected: current);
    if (alert != null) await app.settings.save(restEndAlert: alert);
  }

  Future<void> _pickDay(BuildContext context) async {
    final day = await pickOne(context, 'First day of the week', [for (final (i, d) in weekdayNames.indexed) (i + 1, d)]);
    if (day != null) await app.settings.save(weekStartDay: day);
  }

  static String _time(int minute) => '${'${minute ~/ 60}'.padLeft(2, '0')}:${'${minute % 60}'.padLeft(2, '0')}';

  Future<int?> _pickMinute(BuildContext context, int minute) async {
    final time = await pickTime(context, DateTime(2000, 1, 1, minute ~/ 60, minute % 60));
    return time == null ? null : time.hour * 60 + time.minute;
  }

  Future<void> _editFoodTimes(BuildContext context, AppSettings s) async {
    final first = await pickOne(context, 'Log food', [
      (true, 'First time: ${_time(s.foodReminderMinute1)}'),
      (false, 'Second time: ${_time(s.foodReminderMinute2)}'),
    ]);
    if (first == null || !context.mounted) return;
    final minute = await _pickMinute(context, first ? s.foodReminderMinute1 : s.foodReminderMinute2);
    if (minute == null) return;
    await app.settings
        .save(foodReminderMinute1: first ? minute : null, foodReminderMinute2: first ? null : minute);
  }

  Future<void> _editWeightTime(BuildContext context, AppSettings s) async {
    final day = await pickOne(context, 'Log weight', [
      (true, 'Day: ${weekdayNames[s.weightReminderDay - 1]}'),
      (false, 'Time: ${_time(s.weightReminderMinute)}'),
    ]);
    if (day == null || !context.mounted) return;
    if (day) {
      final picked =
          await pickOne(context, 'Reminder day', [for (final (i, d) in weekdayNames.indexed) (i + 1, d)]);
      if (picked != null) await app.settings.save(weightReminderDay: picked);
    } else {
      final minute = await _pickMinute(context, s.weightReminderMinute);
      if (minute != null) await app.settings.save(weightReminderMinute: minute);
    }
  }

  /// The row changes the times; the switch turns the reminder on or off.
  Widget _reminder(String title, String when, bool on, ValueChanged<bool> onChanged, VoidCallback onEdit) => AppTile(
      title: title,
      subtitle: when,
      trailing: Semantics(
          container: true, label: '$title reminder', child: ShadSwitch(value: on, onChanged: onChanged)),
      onTap: onEdit);

  Widget _switch(String title, bool value, ValueChanged<bool> onChanged, {String? subtitle}) => MergeSemantics(
        child: AppTile(
            title: title,
            subtitle: subtitle,
            trailing: ShadSwitch(value: value, onChanged: onChanged),
            onTap: () => onChanged(!value)),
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
                AppTile(
                    title: 'Rest end alert', subtitle: s.restEndAlert.label, onTap: () => _pickAlert(context, s.restEndAlert)),
              ]),
              const SizedBox(height: 6),
              const AppSectionLabel('Calories Burnt'),
              AppGroup(children: [
                _switch('Add Calories Burnt to calories left', s.addBurntToLeft,
                    (v) => app.settings.save(addBurntToLeft: v),
                    subtitle: 'Off: workouts still show their kcal, but your daily total ignores them'),
              ]),
              const SizedBox(height: 6),
              const AppSectionLabel('Food'),
              AppGroup(children: [
                AppTile(
                    title: 'Eating Window',
                    subtitle: s.eatingWindowOn
                        ? '${clockText(s.eatingWindow.start)} – ${clockText(s.eatingWindow.end)} (${s.eatingWindow.preset.label})'
                        : 'Off',
                    onTap: () => pushScreen<void>(context, EatingWindowScreen(app: app))),
              ]),
              const SizedBox(height: 6),
              const AppSectionLabel('Calendar'),
              AppGroup(children: [
                AppTile(
                    title: 'First day of the week',
                    subtitle: weekdayNames[s.weekStartDay - 1],
                    onTap: () => _pickDay(context)),
              ]),
              const SizedBox(height: 6),
              const AppSectionLabel('Reminders'),
              AppGroup(children: [
                _reminder(
                    'Log food',
                    '${_time(s.foodReminderMinute1)} and ${_time(s.foodReminderMinute2)}',
                    s.foodReminderOn,
                    (v) => app.settings.save(foodReminderOn: v),
                    () => _editFoodTimes(context, s)),
                _reminder(
                    'Log weight',
                    '${weekdayNames[s.weightReminderDay - 1]}s at ${_time(s.weightReminderMinute)}',
                    s.weightReminderOn,
                    (v) => app.settings.save(weightReminderOn: v),
                    () => _editWeightTime(context, s)),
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
