import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import 'app/providers.dart';
import 'app/sidequest_app.dart';
import 'data/local/database.dart';
import 'data/repositories/content_repository.dart';
import 'data/repositories/daily_recommendation_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'services/ai_settings_store.dart';
import 'services/reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = SideQuestDatabase();
  final content = ContentRepository(db);
  final progress = ProgressRepository(db);
  await content.seedIfEmpty();
  await DailyRecommendationRepository(db).ensureToday(
    quests: await content.allSideQuests(),
    states: await progress.watchConceptStates().first,
    completed: await progress.watchCompletedQuestIds().first,
  );
  final aiConfiguration = await AiSettingsStore().read();
  if (!kIsWeb) {
    await ReminderService.instance.initialize();
  }

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        aiConfigurationProvider.overrideWith((ref) => aiConfiguration),
      ],
      child: const SideQuestApp(),
    ),
  );
}
