import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../progress/progress_repository.dart';
import '../storage/database.dart';

const defaultReminderTime = TimeOfDay(hour: 19, minute: 30);

final notificationsProvider = Provider((ref) => DeviceNotifications());

/// What someone decided about the reminder.
sealed class ReminderChoice {
  const ReminderChoice();
}

class NotAsked extends ReminderChoice {
  const NotAsked();
}

class NoReminder extends ReminderChoice {
  const NoReminder();
}

class RemindAt extends ReminderChoice {
  const RemindAt(this.time);
  final TimeOfDay time;
}

final reminderProvider = AsyncNotifierProvider<Reminder, ReminderChoice>(
  Reminder.new,
);

class Reminder extends AsyncNotifier<ReminderChoice> {
  static const _key = 'reminder';

  @override
  Future<ReminderChoice> build() async =>
      switch (await ref.read(databaseProvider).setting(_key)) {
        null => const NotAsked(),
        'off' => const NoReminder(),
        final time => RemindAt(
          TimeOfDay(
            hour: int.parse(time.split(':').first),
            minute: int.parse(time.split(':').last),
          ),
        ),
      };

  /// False when the phone does not allow notifications.
  Future<bool> turnOn(TimeOfDay time) async {
    if (!await ref.read(notificationsProvider).askPermission()) return false;
    await _save(RemindAt(time), '${time.hour}:${time.minute}');
    await refresh();
    return true;
  }

  Future<void> turnOff() async {
    await _save(const NoReminder(), 'off');
    await ref.read(notificationsProvider).cancelAll();
  }

  /// Plans the next two weeks again, without today once something was
  /// answered. After two weeks away the reminders stop.
  Future<void> refresh() async {
    final choice = await future;
    final record = ref.read(learningRecordProvider).valueOrNull;
    if (choice is! RemindAt || record == null) return;
    final now = DateTime.now();
    final isDone = record.answers.lastOrNull?.day == record.today;
    await ref
        .read(notificationsProvider)
        .replaceAll(
          [
            for (var day = isDone ? 1 : 0; day < 14; day++)
              DateTime(
                now.year,
                now.month,
                now.day + day,
                choice.time.hour,
                choice.time.minute,
              ),
          ].where((time) => time.isAfter(now)),
        );
  }

  Future<void> _save(ReminderChoice choice, String value) async {
    await ref.read(databaseProvider).saveSetting(_key, value);
    state = AsyncData(choice);
  }
}

class DeviceNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _plugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
  );

  bool get isAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> askPermission() async {
    await _ready;
    return await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  Future<void> replaceAll(Iterable<DateTime> times) async {
    await cancelAll();
    for (final (id, time) in times.indexed) {
      await _plugin.zonedSchedule(
        id,
        'A few short decisions',
        'Two minutes each. Stop whenever you like.',
        tz.TZDateTime.from(time, tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily',
            'Daily reminder',
            channelDescription: 'One reminder a day, at the time you choose.',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelAll() async {
    await _ready;
    await _plugin.cancelAll();
  }
}
