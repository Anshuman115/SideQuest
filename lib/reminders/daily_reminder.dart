import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Asks for permission and schedules the reminder. Browsers cannot schedule
/// local notifications, so this does nothing on web.
Future<void> scheduleDailyReminder() async {
  if (kIsWeb) return;
  final notifications = FlutterLocalNotificationsPlugin();
  await notifications.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  await notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();
  await notifications.periodicallyShow(
    702,
    'Your next system decision is ready',
    'Open SideQuest for one short HLD interview drill.',
    RepeatInterval.daily,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'sidequest_learning',
        'Learning reminders',
        channelDescription: 'One short system design decision each evening.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}
