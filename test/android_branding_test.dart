import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File('android/app/src/main/$path').readAsStringSync();

void main() {
  test('the launcher name is Rep & Plate', () {
    expect(_read('AndroidManifest.xml'), contains('android:label="@string/app_name"'));
    expect(_read('res/values/strings.xml'), contains('<string name="app_name">Rep &amp; Plate</string>'));
  });

  test('the package and application id stay rep_plate', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "com.wijayaputra.rep_plate"'));
    expect(gradle, contains('namespace = "com.wijayaputra.rep_plate"'));
  });

  test('the launcher icon and the native splash use the same logo drawable', () {
    final icon = _read('res/mipmap-anyDpi-v26/ic_launcher.xml');
    expect(icon, contains('@drawable/ic_logo_foreground'));
    expect(_read('res/values/strings.xml'), contains('#2B4CFF'));
    expect(_read('res/values/styles.xml'), contains('@drawable/ic_logo_foreground'));
    expect(_read('res/drawable/launch_background.xml'), contains('@drawable/ic_logo_foreground'));
    expect(File('android/app/src/main/res/drawable/ic_logo_foreground.xml').existsSync(), isTrue);
  });

  test('the notification icon is one white drawable that a release build keeps', () {
    expect(_read('res/drawable/ic_stat_notify.xml'), allOf(contains('#FFFFFF'), contains('<vector')));
    expect(_read('res/raw/keep.xml'), contains('tools:keep="@drawable/ic_stat_notify"'));
    for (final f in ['training/android_rest', 'review/android_review', 'reminders/android_reminder']) {
      expect(File('lib/${f}_notifier.dart').readAsStringSync(), isNot(contains('ic_launcher')));
    }
  });
}
