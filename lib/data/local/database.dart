import 'package:drift/drift.dart';

import 'database_connection.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Concepts,
    ConceptRelationships,
    Sidequests,
    SidequestOptions,
    SidequestConcepts,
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
  int get schemaVersion => 7;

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
    },
  );
}
