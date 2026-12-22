import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../progress/progress_repository.dart';
import '../reminders/reminder.dart';
import '../settings/theme_setting.dart';
import '../ui/theme.dart';
import 'home_screen.dart';

class SideQuestApp extends ConsumerStatefulWidget {
  const SideQuestApp({super.key});

  @override
  ConsumerState<SideQuestApp> createState() => _SideQuestAppState();
}

class _SideQuestAppState extends ConsumerState<SideQuestApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The date, the time zone and the phone settings can change meanwhile.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(todayProvider);
        ref.invalidate(notificationsAllowedProvider);
        ref.read(reminderProvider.notifier).refresh();
      },
    );
    ref.listenManual(
      learningRecordProvider,
      (_, _) => ref.read(reminderProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SideQuest',
    debugShowCheckedModeBanner: false,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    home: const HomeScreen(),
  );
}
