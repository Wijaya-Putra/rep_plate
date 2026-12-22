import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../notification_icon.dart';
import 'weekly_review.dart';

/// Weekly notification that opens the Weekly Review when tapped ([onOpen]).
/// Not unit tested: it needs a phone.
class AndroidReviewNotifier implements ReviewNotifier {
  AndroidReviewNotifier(this.onOpen);

  static const _id = 45;
  final void Function() onOpen;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= () async {
        tz.initializeTimeZones();
        tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
        await _plugin.initialize(
            settings: const InitializationSettings(android: AndroidInitializationSettings(notificationIcon)),
            // The handler gets the taps of all notifications of the app.
            onDidReceiveNotificationResponse: (r) {
              if (r.id == _id) onOpen();
            });
        final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await android?.requestNotificationsPermission();
        await android?.requestExactAlarmsPermission();
      }();

  /// True when a tap on the notification started the app.
  Future<bool> launchedByNotification() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return (details?.didNotificationLaunchApp ?? false) && details?.notificationResponse?.id == _id;
  }

  @override
  Future<void> schedule(DateTime at) async {
    await _init();
    await _plugin.zonedSchedule(
      id: _id,
      title: 'Weekly Review',
      body: 'Your week is ready.',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('weekly_review', 'Weekly Review',
              importance: Importance.high, priority: Priority.high)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
}
