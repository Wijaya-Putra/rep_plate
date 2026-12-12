import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'rest_timer.dart';

/// Schedules the notification with an exact Android alarm, so it fires with the screen off.
/// It does not call `initialize`: the plugin is one object, and that would remove the tap handler of the
/// Weekly Review. The alarm itself needs a phone to test.
class AndroidRestNotifier implements RestNotifier {
  static const _id = 38;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= () async {
        tz.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
        final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await android?.requestNotificationsPermission();
        await android?.requestExactAlarmsPermission();
      }();

  @override
  Future<void> schedule(DateTime at, {required bool vibrate}) async {
    await _init();
    await _plugin.zonedSchedule(
      id: _id,
      title: 'Rest is over',
      body: 'Start your next Set.',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      // Android fixes the vibration of a channel when it is created, so each choice has its own channel.
      notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
              vibrate ? 'rest_timer' : 'rest_timer_still', vibrate ? 'Rest timer' : 'Rest timer (no vibration)',
              icon: '@mipmap/ic_launcher',
              enableVibration: vibrate, importance: Importance.high, priority: Priority.high)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }
}
