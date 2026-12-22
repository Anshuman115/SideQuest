import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connection.dart';
import 'tables.dart';

part 'database.g.dart';

final databaseProvider = Provider<SideQuestDatabase>((ref) {
  final database = SideQuestDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Holds only what the user did. Quests and concepts are code, in
/// `lib/content`.
@DriftDatabase(
  tables: [
    UserConceptStates,
    UserSidequestInteractions,
    AppSettings,
    Bookmarks,
    DailyRecommendations,
    InterviewSessions,
    InterviewMessages,
    InterviewReviews,
    MentorMessages,
  ],
)
class SideQuestDatabase extends _$SideQuestDatabase {
  SideQuestDatabase() : super(openDatabaseConnection('sidequest'));
  SideQuestDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(
          userSidequestInteractions,
          userSidequestInteractions.lastOpenedAt,
        );
        await m.addColumn(
          userSidequestInteractions,
          userSidequestInteractions.reopenCount,
        );
      }
      if (from < 3) await m.createTable(dailyRecommendations);
      if (from < 4) {
        await m.createTable(interviewSessions);
        await m.createTable(interviewMessages);
      }
      if (from < 5) await m.createTable(mentorMessages);
      if (from < 6) await m.createTable(interviewReviews);
      if (from < 7) await m.createTable(appSettings);
      if (from < 8) await _dropCuratedContent(m);
    },
  );

  /// One transaction, because a column that is already gone would make a
  /// second attempt fail.
  Future<void> _dropCuratedContent(Migrator m) => transaction(() async {
    for (final table in const [
      'concepts',
      'concept_relationships',
      'sidequests',
      'sidequest_options',
      'sidequest_concepts',
    ]) {
      await m.deleteTable(table);
    }
    for (final derivedColumn in const [
      'exposure_count',
      'mastery_score',
      'confidence_score',
    ]) {
      await m.dropColumn(userConceptStates, derivedColumn);
    }
  });
}
