import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/side_quest.dart';
import '../storage/database.dart';
import 'concept_state.dart';
import 'quest_attempt.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => ProgressRepository(ref.watch(databaseProvider)),
);
final conceptStatesProvider = StreamProvider<ConceptStates>(
  (ref) => ref.watch(progressRepositoryProvider).watchConceptStates(),
);
final questHistoryProvider = StreamProvider<List<QuestHistoryEntry>>(
  (ref) => ref.watch(progressRepositoryProvider).watchHistory(),
);

class QuestHistoryEntry {
  const QuestHistoryEntry({
    required this.questId,
    required this.reopenCount,
    this.completedAt,
  });

  final String questId;
  final int reopenCount;

  /// The latest answer. Answering again during a review moves it forward.
  final DateTime? completedAt;
  bool get isCompleted => completedAt != null;
}

class ProgressRepository {
  ProgressRepository(this._db);
  final SideQuestDatabase _db;

  static const _draftPrefix = 'draft/';

  Stream<ConceptStates> watchConceptStates() =>
      _db.select(_db.userConceptStates).watch().map(_states);

  /// Where the user is with each of [quests]: an earlier answer, a choice they
  /// have not committed to, or a fresh start.
  Future<Map<String, QuestAttempt>> attempts(
    Iterable<SideQuest> quests,
    DateTime now,
  ) async {
    final states = _states(await _db.select(_db.userConceptStates).get());
    final rows = {
      for (final row in await _db.select(_db.userSidequestInteractions).get())
        row.sidequestId: row,
    };
    final drafts = {
      for (final row in await (_db.select(
        _db.appSettings,
      )..where((tbl) => tbl.key.like('$_draftPrefix%'))).get())
        row.key: row.value,
    };
    return {
      for (final quest in quests)
        quest.id: _attempt(
          quest,
          rows[quest.id],
          draft: drafts['$_draftPrefix${quest.id}'],
          isDue: quest.isDue(states, now),
        ),
    };
  }

  /// Keeps a choice the user has not committed to.
  Future<void> saveDraft(String questId, QuestOption choice) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          key: '$_draftPrefix$questId',
          value: choice.id,
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// Most recently opened first.
  Stream<List<QuestHistoryEntry>> watchHistory() =>
      (_db.select(
        _db.userSidequestInteractions,
      )..orderBy([(tbl) => OrderingTerm.desc(tbl.lastOpenedAt)])).watch().map(
        (rows) => [
          for (final row in rows)
            QuestHistoryEntry(
              questId: row.sidequestId,
              reopenCount: row.reopenCount,
              completedAt: row.completedAt,
            ),
        ],
      );

  Future<void> recordOpened(String questId) {
    final table = _db.userSidequestInteractions;
    final now = Value(DateTime.now());
    return _db
        .into(table)
        .insert(
          UserSidequestInteractionsCompanion.insert(
            sidequestId: questId,
            lastOpenedAt: now,
          ),
          onConflict: DoUpdate(
            (old) => UserSidequestInteractionsCompanion.custom(
              lastOpenedAt: Variable(now.value),
              reopenCount: old.reopenCount + const Constant(1),
            ),
          ),
        );
  }

  Future<void> recordAnswer(SideQuest quest, QuestOption choice) {
    final now = DateTime.now();
    return _db.transaction(() async {
      await _db
          .into(_db.userSidequestInteractions)
          .insertOnConflictUpdate(
            UserSidequestInteractionsCompanion.insert(
              sidequestId: quest.id,
              selectedOptionId: Value(choice.id),
              completedAt: Value(now),
              lastOpenedAt: Value(now),
            ),
          );
      await (_db.delete(
        _db.appSettings,
      )..where((tbl) => tbl.key.equals('$_draftPrefix${quest.id}'))).go();
      for (final concept in quest.concepts) {
        final row = await (_db.select(
          _db.userConceptStates,
        )..where((tbl) => tbl.conceptId.equals(concept.id))).getSingleOrNull();
        final state = (row == null ? const ConceptState() : _state(row))
            .answered(correctly: choice.isCorrect, at: now);
        await _db
            .into(_db.userConceptStates)
            .insertOnConflictUpdate(
              UserConceptStatesCompanion.insert(
                conceptId: concept.id,
                correctAnswers: Value(state.correct),
                incorrectAnswers: Value(state.incorrect),
                firstSeenAt: Value(row?.firstSeenAt ?? now),
                lastSeenAt: Value(state.lastSeen),
                nextReviewAt: Value(state.nextReviewAt),
              ),
            );
      }
    });
  }
}

ConceptState _state(UserConceptStateRow row) => ConceptState(
  correct: row.correctAnswers,
  incorrect: row.incorrectAnswers,
  lastSeen: row.lastSeenAt,
  nextReviewAt: row.nextReviewAt,
);
