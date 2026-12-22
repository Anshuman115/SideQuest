import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../ai/ai_provider.dart';
import '../storage/database.dart';
import 'interview_review.dart';

final interviewRepositoryProvider = Provider<InterviewRepository>(
  (ref) => InterviewRepository(ref.watch(databaseProvider)),
);
final interviewSessionsProvider =
    StreamProvider.autoDispose<List<InterviewSession>>(
      (ref) => ref.watch(interviewRepositoryProvider).watchSessions(),
    );
final interviewAnswersProvider = StreamProvider.autoDispose
    .family<List<InterviewAnswer>, String>(
      (ref, sessionId) =>
          ref.watch(interviewRepositoryProvider).watchAnswers(sessionId),
    );
final interviewReviewsProvider = StreamProvider.autoDispose
    .family<Map<int, InterviewReview>, String>(
      (ref, sessionId) =>
          ref.watch(interviewRepositoryProvider).watchReviews(sessionId),
    );

class InterviewSession {
  const InterviewSession({
    required this.id,
    required this.topic,
    required this.updatedAt,
  });
  final String id;
  final String topic;
  final DateTime updatedAt;
}

class InterviewAnswer {
  const InterviewAnswer(this.step, this.content);

  /// Index into `interviewSteps`.
  final int step;
  final String content;
}

class InterviewRepository {
  InterviewRepository(this._db);
  final SideQuestDatabase _db;

  Future<InterviewSession> start(String topic) async {
    final session = InterviewSession(
      id: const Uuid().v4(),
      topic: topic,
      updatedAt: DateTime.now(),
    );
    await _db
        .into(_db.interviewSessions)
        .insert(
          InterviewSessionsCompanion.insert(
            id: session.id,
            topic: topic,
            updatedAt: Value(session.updatedAt),
          ),
        );
    return session;
  }

  /// Most recently used first.
  Stream<List<InterviewSession>> watchSessions() =>
      (_db.select(
        _db.interviewSessions,
      )..orderBy([(tbl) => OrderingTerm.desc(tbl.updatedAt)])).watch().map(
        (rows) => [
          for (final row in rows)
            InterviewSession(
              id: row.id,
              topic: row.topic,
              updatedAt: row.updatedAt,
            ),
        ],
      );

  Stream<List<InterviewAnswer>> watchAnswers(String sessionId) =>
      (_db.select(_db.interviewMessages)
            ..where((tbl) => tbl.sessionId.equals(sessionId))
            ..orderBy([(tbl) => OrderingTerm.asc(tbl.step)]))
          .watch()
          .map(
            (rows) => [
              for (final row in rows) InterviewAnswer(row.step, row.content),
            ],
          );

  /// Reviews by step.
  Stream<Map<int, InterviewReview>> watchReviews(String sessionId) =>
      (_db.select(
        _db.interviewReviews,
      )..where((tbl) => tbl.sessionId.equals(sessionId))).watch().map(
        (rows) => {
          for (final row in rows)
            row.step: InterviewReview(
              provider: AiProvider.fromName(row.provider),
              model: row.model,
              rating: row.rating,
              summary: row.summary,
              strengths: row.strengths,
              gaps: row.gaps,
              incorrectAssumptions: row.incorrectAssumptions,
              followUp: row.followUp,
              reviewedAt: row.reviewedAt,
            ),
        },
      );

  /// Replacing an answer deletes its review, so feedback never describes text
  /// the user has changed.
  Future<void> saveAnswer(String sessionId, InterviewAnswer answer) =>
      _db.transaction(() async {
        await (_db.delete(_db.interviewReviews)..where(
              (tbl) =>
                  tbl.sessionId.equals(sessionId) &
                  tbl.step.equals(answer.step),
            ))
            .go();
        await _db
            .into(_db.interviewMessages)
            .insertOnConflictUpdate(
              InterviewMessagesCompanion.insert(
                id: '$sessionId-${answer.step}',
                sessionId: sessionId,
                step: answer.step,
                content: answer.content,
              ),
            );
        await _touch(sessionId);
      });

  Future<void> saveReview(String sessionId, int step, InterviewReview review) =>
      _db.transaction(() async {
        await _db
            .into(_db.interviewReviews)
            .insertOnConflictUpdate(
              InterviewReviewsCompanion.insert(
                sessionId: sessionId,
                step: step,
                provider: review.provider.name,
                model: review.model,
                rating: review.rating,
                summary: review.summary,
                strengths: review.strengths,
                gaps: review.gaps,
                incorrectAssumptions: review.incorrectAssumptions,
                followUp: review.followUp,
                reviewedAt: Value(review.reviewedAt),
              ),
            );
        await _touch(sessionId);
      });

  Future<void> _touch(String sessionId) =>
      (_db.update(_db.interviewSessions)
            ..where((tbl) => tbl.id.equals(sessionId)))
          .write(InterviewSessionsCompanion(updatedAt: Value(DateTime.now())));
}
