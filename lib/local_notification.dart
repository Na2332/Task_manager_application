import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/standalone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // Handle background notification tapped logic here
}

// Singleton pattern
class LocalNotificationService {
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static final LocalNotificationService _notificationService =
      LocalNotificationService._internal();
  factory LocalNotificationService() => _notificationService;
  LocalNotificationService._internal();

  // Initialize the plugin
  Future<void> initialization() async {
    // Initialize timezone
    tz.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    debugPrint('Current Timezone: $timeZoneName');
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    // Android initialization
    final AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    // iOS initialization
    final DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestSoundPermission: false,
      requestBadgePermission: false,
      requestAlertPermission: false,
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: (response) {
      // Handle notification tapped logic here
      debugPrint('📲 Notification tapped: ${response.payload}');
    }, onDidReceiveBackgroundNotificationResponse: notificationTapBackground);
    debugPrint('🔧 Plugin initialized: $flutterLocalNotificationsPlugin');
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'channelId',
        'channelName',
        channelDescription: 'channelDescription',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'notification.aiff',
        subtitle: 'Task Reminder',
      ),
    );
  }

  Future<void> requestExactAlarmPermission() async {
    if (Platform.isAndroid) {
      var status = await Permission.scheduleExactAlarm.status;
      if (status.isDenied) {
        await Permission.scheduleExactAlarm.request();
        await Permission.notification.request();
      }
    }
  }

  Future<void> scheduledNotification(DateTime scheduledDate,
      TimeOfDay scheduledTime, String title, String body) async {
    DateTime combineDateAndTime = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      scheduledTime.hour,
      scheduledTime.minute,
    );
    debugPrint('🕒 Combined DateTime: $combineDateAndTime');
    var scheduledTZDateTime = tz.TZDateTime.from(combineDateAndTime, tz.local);

    if (scheduledTZDateTime.isBefore(tz.TZDateTime.now(tz.local)) ||
        scheduledTZDateTime.isAtSameMomentAs(tz.TZDateTime.now(tz.local))) {
      // Handle past scheduled notification
      scheduledTZDateTime =
          tz.TZDateTime.now(tz.local).add(Duration(minutes: 1));
    }

    // Final scheduled time
    debugPrint('📅 Final scheduled notification time: $scheduledTZDateTime');

    await flutterLocalNotificationsPlugin.zonedSchedule(
      DateTime.now().millisecondsSinceEpoch % 2147483647,
      title,
      body,
      scheduledTZDateTime,
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    // ✅ Confirm notification scheduled
    debugPrint('🔔 Notification scheduled: $title at $scheduledTZDateTime');
  }
}
