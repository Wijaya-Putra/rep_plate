import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rep_plate/settings.dart';
import 'package:rep_plate/training/android_rest_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // `initialize` replaces the tap handler of the one plugin object, so the Weekly Review would not open.
  test('the rest timer schedules without initializing the notification plugin', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    Object? icon;
    messenger.setMockMethodCallHandler(const MethodChannel('flutter_timezone'),
        (_) async => {'identifier': 'Asia/Jakarta'});
    messenger.setMockMethodCallHandler(const MethodChannel('dexterous.com/flutter/local_notifications'), (call) async {
      calls.add(call.method);
      if (call.method == 'zonedSchedule') icon = ((call.arguments as Map)['platformSpecifics'] as Map)['icon'];
      return true;
    });

    await AndroidRestNotifier().schedule(DateTime.now().add(const Duration(minutes: 1)), alert: RestEndAlert.softSound);

    expect(calls, contains('zonedSchedule'));
    expect(icon, '@drawable/ic_stat_notify'); // white on transparent; Android draws only its shape
    expect(calls, isNot(contains('initialize')));
  });
}
