import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/side_quest.dart';
import '../storage/database.dart';
import 'concept_state.dart';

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

  Stream<ConceptStates> watchConceptStates() => _db
      .select(_db.userConceptStates)
      .watch()
      .map((rows) => {for (final row in rows) row.conceptId: _state(row)});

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
            ),
          );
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
