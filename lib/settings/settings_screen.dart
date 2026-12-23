import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_configuration.dart';
import '../reminders/reminder.dart';
import '../reminders/reminder_offer.dart';
import '../ui/layout.dart';
import '../ui/option_row.dart';
import '../ui/theme.dart';
import 'ai_settings_screen.dart';
import 'theme_setting.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _themes = {
    ThemeMode.system: 'Same as the phone',
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeModeProvider);
    final ai = ref.watch(aiConfigurationProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Settings')),
      body: ReadingList(
        children: [
          const GroupTitle('Theme', top: 8),
          const SizedBox(height: 4),
          for (final MapEntry(key: mode, value: label) in _themes.entries)
            OptionRow(
              label: label,
              isSelected: mode == theme,
              onTap: () => ref.read(themeModeProvider.notifier).choose(mode),
            ),
          if (ref.watch(notificationsProvider).isAvailable) ...[
            const GroupTitle('Reminder'),
            const _ReminderRows(),
          ],
          const GroupTitle('AI'),
          const SizedBox(height: 4),
          LinkRow(
            title: 'AI provider',
            detail: 'For questions about a quest and checking your designs',
            status: ai == null || !ai.isReady ? 'Off' : ai.provider.label,
            onTap: () => openAiSettings(context),
          ),
          const GroupTitle('About'),
          const Para(
            'Everything you do stays on this phone. There is no account. '
            'Clearing the app data in the phone settings deletes it all.',
            top: 4,
          ),
          const SizedBox(height: 8),
          LinkRow(
            title: 'Licenses',
            onTap: () =>
                showLicensePage(context: context, applicationName: 'SideQuest'),
          ),
        ],
      ),
    );
  }
}

class _ReminderRows extends ConsumerWidget {
  const _ReminderRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(reminderProvider).valueOrNull;
    final time = choice is RemindAt ? choice.time : null;
    final isBlocked =
        ref.watch(notificationsAllowedProvider).valueOrNull == false;
    return Column(
      children: [
        SwitchListTile(
          contentPadding: sideMargin,
          title: Text('One reminder a day', style: context.text.bodyLarge),
          value: time != null,
          onChanged: (isOn) => isOn
              ? pickReminderTime(context, ref)
              : ref.read(reminderProvider.notifier).turnOff(),
        ),
        if (time != null) ...[
          LinkRow(
            title: 'Time',
            status: time.format(context),
            onTap: () => pickReminderTime(context, ref, start: time),
          ),
          if (isBlocked)
            const Para(
              'Notifications for SideQuest are blocked in the phone settings.',
            ),
        ],
      ],
    );
  }
}
