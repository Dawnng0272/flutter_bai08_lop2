import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notificationsPlugin.initialize(initSettings);
  }

  // Hiển thị thông báo tức thời
  Future<void> showInstantNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'vocab_instant_channel',
      'Thông báo tức thời',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  // Thiết lập lịch hẹn giờ nhắc nhở sau 10 phút
  Future<void> scheduleNotification(int id, String word, String meaning) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'vocab_schedule_channel',
      'Lịch nhắc học tập',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);

    // Thay đổi thành Duration(minutes: 10) khi nộp bài bài tập thực tế
    final tz.TZDateTime scheduledDate =
        tz.TZDateTime.now(tz.local).add(const Duration(minutes: 10));

    await _notificationsPlugin.zonedSchedule(
      id,
      'Ôn từ vựng mới ⏰',
      '$word - $meaning',
      scheduledDate,
      details,
      // androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // Hủy thông báo theo ID lịch nhắc
  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}