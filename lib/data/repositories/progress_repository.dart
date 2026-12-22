import 'package:drift/drift.dart';

import '../../domain/models.dart';
import '../../domain/recommendation_engine.dart';
import '../local/database.dart';

/// Owns user_concept_states + user_sidequest_interactions on-device: the
/// mastery and completion signal the recommendation engine and feed read
/// from. Single local user per install; no auth, no remote sync.
class ProgressRepository {
  ProgressRepository(this._db);
  final SideQuestDatabase _db;

  static const _feedPositionKey = 'feed_position';

  Future<String?> savedFeedPosition() async {
    final row = await (_db.select(_db.appSettings)
          ..where((table) => table.key.equals(_feedPositionKey)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> saveFeedPosition(String sidequestId) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: _feedPositionKey,
            value: sidequestId,
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Stream<Map<String, ConceptState>> watchConceptStates() => _db
      .select(_db.userConceptStates)
      .watch()
      .map(
        (rows) => {
          for (final row in rows)
            row.conceptId: ConceptState(
              exposures: row.exposureCount,
              mastery: row.masteryScore,
              lastSeen: row.lastSeenAt,
              nextReviewAt: row.nextReviewAt,
            ),
        },
      );

  Stream<Set<String>> watchCompletedQuestIds() =>
      (_db.select(_db.userSidequestInteractions)
            ..where((tbl) => tbl.completedAt.isNotNull()))
          .watch()
          .map((rows) => rows.map((r) => r.sidequestId).toSet());

  Stream<Set<String>> watchSeenQuestIds() => _db
      .select(_db.userSidequestInteractions)
      .watch()
      .map((rows) => rows.map((row) => row.sidequestId).toSet());

  Stream<List<QuestHistoryEntry>> watchHistory() =>
      (_db.select(
        _db.userSidequestInteractions,
      )..orderBy([(tbl) => OrderingTerm.desc(tbl.lastOpenedAt)])).watch().map(
        (rows) => rows
            .map(
              (row) => QuestHistoryEntry(
                sidequestId: row.sidequestId,
                selectedOptionId: row.selectedOptionId,
                firstSeenAt: row.createdAt,
                lastOpenedAt: row.lastOpenedAt ?? row.createdAt,
                completedAt: row.completedAt,
                reopenCount: row.reopenCount,
              ),
            )
            .toList(),
      );

  Future<void> recordSeen(String sidequestId) async {
    final now = DateTime.now();
    final existing = await (_db.select(
      _db.userSidequestInteractions,
    )..where((tbl) => tbl.sidequestId.equals(sidequestId))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.userSidequestInteractions)
          .insert(
            UserSidequestInteractionsCompanion.insert(
              sidequestId: sidequestId,
              lastOpenedAt: Value(now),
            ),
          );
      return;
    }
    await (_db.update(
      _db.userSidequestInteractions,
    )..where((tbl) => tbl.sidequestId.equals(sidequestId))).write(
      UserSidequestInteractionsCompanion(
        lastOpenedAt: Value(now),
        reopenCount: Value(existing.reopenCount + 1),
      ),
    );
  }

  Future<void> recordCompletion({
    required SideQuest quest,
    required QuestOption selectedOption,
  }) async {
    final now = DateTime.now();
    await _db.transaction(() async {
      await _db
          .into(_db.userSidequestInteractions)
          .insertOnConflictUpdate(
            UserSidequestInteractionsCompanion.insert(
              sidequestId: quest.id,
              selectedOptionId: Value(selectedOption.id),
              completedAt: Value(now),
            ),
          );

      for (final conceptId in quest.concepts) {
        final existing = await (_db.select(
          _db.userConceptStates,
        )..where((tbl) => tbl.conceptId.equals(conceptId))).getSingleOrNull();

        final exposures = (existing?.exposureCount ?? 0) + 1;
        final correct =
            (existing?.correctAnswers ?? 0) +
            (selectedOption.isCorrect ? 1 : 0);
        final incorrect =
            (existing?.incorrectAnswers ?? 0) +
            (selectedOption.isCorrect ? 0 : 1);
        final mastery = (correct / (correct + incorrect)).clamp(0.0, 1.0);
        final reviewInDays = mastery > .7 ? 7 : (mastery > .4 ? 3 : 1);

        await _db
            .into(_db.userConceptStates)
            .insertOnConflictUpdate(
              UserConceptStatesCompanion.insert(
                conceptId: conceptId,
                exposureCount: Value(exposures),
                correctAnswers: Value(correct),
                incorrectAnswers: Value(incorrect),
                masteryScore: Value(mastery),
                confidenceScore: Value(mastery),
                firstSeenAt: Value(existing?.firstSeenAt ?? now),
                lastSeenAt: Value(now),
                nextReviewAt: Value(now.add(Duration(days: reviewInDays))),
              ),
            );
      }
    });
  }
}
