import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class AdhanNotificationService {
  static final _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzdata.initializeTimeZones();

    const android = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings =
        InitializationSettings(android: android);

    await _notifications.initialize(settings);
  }

  static Future<void> scheduleAdhan({
    required int id,
    required String prayerName,
    required DateTime time,
  }) async {
    await _notifications.zonedSchedule(
      id,
      'Adhan',
      "C’est l’heure de $prayerName",
      tz.TZDateTime.from(time, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'adhan_channel',
          'Adhan',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound:
              RawResourceAndroidNotificationSound('adhan'),
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation
              .absoluteTime,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
