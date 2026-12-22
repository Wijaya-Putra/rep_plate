import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../notification_icon.dart';
import 'reminders.dart';

/// The reminders as Android notifications. A tap opens the app.
/// It does not call `initialize`: the plugin is one object, and that would remove the tap handler of the
/// Weekly Review. Not unit tested: it needs a phone.
class AndroidReminderNotifier implements ReminderNotifier {
  static const _firstId = 67;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _zone;

  Future<void> _initZone() => _zone ??= () async {
        tz.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
      }();

  @override
  Future<void> schedule(Reminder reminder, DateTime at) async {
    await _initZone();
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    final weight = reminder == Reminder.weight;
    await _plugin.zonedSchedule(
      id: _firstId + reminder.index,
      title: weight ? 'Log your weight' : 'Log your food',
      body: weight ? 'Add your weight for today.' : 'Add what you ate to your diary.',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('reminders', 'Reminders',
              icon: notificationIcon, importance: Importance.defaultImportance)),
      // shortcut: inexact alarms can be some minutes late but need no extra permission; use exact if users complain.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: weight ? DateTimeComponents.dayOfWeekAndTime : DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(Reminder reminder) => _plugin.cancel(id: _firstId + reminder.index);
}
