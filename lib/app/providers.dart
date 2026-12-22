import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/database.dart';
import '../data/repositories/bookmark_repository.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/daily_recommendation_repository.dart';
import '../data/repositories/interview_repository.dart';
import '../data/repositories/mentor_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../domain/models.dart';
import '../domain/recommendation_engine.dart';
import '../domain/ai_models.dart';
import '../services/ai_mentor_service.dart';
import '../services/ai_settings_store.dart';

/// Overridden in main() with the db opened + seeded during bootstrap, so
/// the widget tree never has to render a loading state for it.
final databaseProvider = Provider<SideQuestDatabase>(
  (ref) => throw UnimplementedError('overridden in main()'),
);

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(ref.watch(databaseProvider)),
);
final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(databaseProvider)),
);
final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(ref.watch(databaseProvider)),
);
final dailyRecommendationRepositoryProvider =
    Provider<DailyRecommendationRepository>(
      (ref) => DailyRecommendationRepository(ref.watch(databaseProvider)),
    );
final interviewRepositoryProvider = Provider<InterviewRepository>(
  (ref) => InterviewRepository(ref.watch(databaseProvider)),
);
final mentorRepositoryProvider = Provider<MentorRepository>(
  (ref) => MentorRepository(ref.watch(databaseProvider)),
);
final aiSettingsStoreProvider = Provider<AiSettingsStore>(
  (ref) => AiSettingsStore(),
);
final aiMentorServiceProvider = Provider<AiMentorService>(
  (ref) => AiMentorService(),
);

final conceptsProvider = StreamProvider<List<Concept>>(
  (ref) => ref.watch(contentRepositoryProvider).watchConcepts(),
);
final sideQuestsProvider = StreamProvider<List<SideQuest>>(
  (ref) => ref.watch(contentRepositoryProvider).watchSideQuests(),
);
final conceptStatesProvider = StreamProvider<Map<String, ConceptState>>(
  (ref) => ref.watch(progressRepositoryProvider).watchConceptStates(),
);
final completedQuestIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(progressRepositoryProvider).watchCompletedQuestIds(),
);
final seenQuestIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(progressRepositoryProvider).watchSeenQuestIds(),
);
final questHistoryProvider = StreamProvider<List<QuestHistoryEntry>>(
  (ref) => ref.watch(progressRepositoryProvider).watchHistory(),
);
final bookmarkedIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchBookmarkedIds(),
);
final dailyQuestIdsProvider = StreamProvider<List<String>>(
  (ref) => ref.watch(dailyRecommendationRepositoryProvider).watchToday(),
);

/// Loaded once at startup and replaced atomically when AI Settings are saved.
final aiConfigurationProvider = StateProvider<AiConfiguration>(
  (ref) => const AiConfiguration(provider: AiProvider.gemini),
);

/// Deterministic feed ranking: unseen/weak/due concepts surface first,
/// completed quests drop out. Recomputes whenever any input stream ticks.
final rankedFeedProvider = Provider<List<SideQuest>>((ref) {
  final quests = ref.watch(sideQuestsProvider).valueOrNull ?? const [];
  final states = ref.watch(conceptStatesProvider).valueOrNull ?? const {};
  final completed =
      ref.watch(completedQuestIdsProvider).valueOrNull ?? const {};
  return const RecommendationEngine().rank(
    candidates: quests,
    conceptStates: states,
    completedQuestIds: completed,
    now: DateTime.now(),
  );
});
