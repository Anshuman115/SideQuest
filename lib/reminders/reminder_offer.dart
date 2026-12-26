import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/layout.dart';
import '../ui/theme.dart';
import 'reminder.dart';

/// Asks once, after the first finished day, whether to send a reminder.
class ReminderOffer extends ConsumerWidget {
  const ReminderOffer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOpen =
        ref.watch(notificationsProvider).isAvailable &&
        ref.watch(reminderProvider).valueOrNull is NotAsked;
    if (!isOpen) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const GroupTitle('Want a reminder tomorrow?', top: 36),
        const Para(
          'One notification a day. You can turn it off in Settings.',
          top: 4,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => pickReminderTime(context, ref),
                child: const Text('Choose a time'),
              ),
              TextButton(
                onPressed: ref.read(reminderProvider.notifier).turnOff,
                child: const Text('No thanks'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Asks for a time, then for permission, and says so when it is refused.
Future<void> pickReminderTime(
  BuildContext context,
  WidgetRef ref, {
  TimeOfDay start = defaultReminderTime,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final reminder = ref.read(reminderProvider.notifier);
  final time = await showTimePicker(
    context: context,
    initialTime: start,
    // The clock would push the buttons off a short screen.
    initialEntryMode: context.isShort
        ? TimePickerEntryMode.input
        : TimePickerEntryMode.dial,
    // AM and PM have a fixed width.
    builder: (_, picker) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.34, child: picker!),
  );
  if (time == null || await reminder.turnOn(time)) return;
  messenger.showSnackBar(
    const SnackBar(
      content: Text(
        'Notifications are off for SideQuest. Allow them in the phone '
        'settings, then try again.',
      ),
    ),
  );
}
