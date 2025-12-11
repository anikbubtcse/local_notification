import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  // Singleton pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Initialize the notification service
  Future<void> initialize() async {
    // Initialize timezone data
    tz.initializeTimeZones();
    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize with settings
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions (Android 13+)
    await _requestPermissions();
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    print('Notification tapped!');
    print('Payload: ${response.payload}');
    // Here you can navigate to specific screens based on payload
  }

  // Request notification permissions
  Future<bool> _requestPermissions() async {
    // Android 13+ requires runtime permission
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    // Request notification permission
    final bool notificationPermission =
        await androidImplementation?.requestNotificationsPermission() ?? false;

    // Request exact alarm permission (Android 12+) - CRITICAL for scheduled notifications
    final bool exactAlarmPermission =
        await androidImplementation?.requestExactAlarmsPermission() ?? false;

    print('Notification permission: $notificationPermission');
    print('Exact alarm permission: $exactAlarmPermission');

    // iOS permission request
    final bool? iosPermission = await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    return (notificationPermission || iosPermission!);
  }

  // Show immediate heads-up notification
  Future<void> showEventNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'event_channel_id', // Channel ID
          'Event Notifications', // Channel name
          channelDescription: 'Notifications for important events',
          importance: Importance.max, // Maximum importance
          priority: Priority.high, // High priority
          showWhen: true,
          enableVibration: true,
          playSound: true,
          visibility: NotificationVisibility.public,
          // This makes it appear as heads-up notification
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          // Custom sound (optional)
          // sound: RawResourceAndroidNotificationSound('notification_sound'),
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive, // iOS 15+
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  // Schedule a notification (SIMPLIFIED VERSION - No timezone issues!)
  // Schedule a notification (CORRECT IMPLEMENTATION)
  Future<void> scheduleEventNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    // 1. Define the notification details (Android & iOS)
    const AndroidNotificationDetails
    androidDetails = AndroidNotificationDetails(
      'event_channel_id', // Must be the same channel ID as in showEventNotification
      'Event Notifications',
      channelDescription: 'Notifications for important events',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // 2. Schedule the notification using the operating system's services
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(
        scheduledTime,
        tz.local,
      ), // Convert DateTime to TZDateTime
      notificationDetails,
      payload: payload,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle, // CRITICAL for accuracy
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    print(
      'Notification correctly scheduled using zonedSchedule for: $scheduledTime',
    );
  }

  // Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Get pending notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
