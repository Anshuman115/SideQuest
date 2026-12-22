import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/ai_models.dart';
import '../local/database.dart';

class InterviewRepository {
  InterviewRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();
  final SideQuestDatabase _db;
  final Uuid _uuid;
  Future<String> start(String topic) async {
    final id = _uuid.v4();
    await _db
        .into(_db.interviewSessions)
        .insert(InterviewSessionsCompanion.insert(id: id, topic: topic));
    return id;
  }

  Stream<List<InterviewSessionRow>> watchSessions() => (_db.select(
    _db.interviewSessions,
  )..orderBy([(tbl) => OrderingTerm.desc(tbl.updatedAt)])).watch();
  Stream<List<InterviewMessageRow>> watchMessages(String sessionId) =>
      (_db.select(_db.interviewMessages)
            ..where((tbl) => tbl.sessionId.equals(sessionId))
            ..orderBy([(tbl) => OrderingTerm.asc(tbl.step)]))
          .watch();

  Stream<Map<int, InterviewReview>> watchReviews(String sessionId) =>
      (_db.select(
        _db.interviewReviews,
      )..where((tbl) => tbl.sessionId.equals(sessionId))).watch().map(
        (rows) => {
          for (final row in rows)
            row.step: InterviewReview(
              provider: AiProvider.fromStorage(row.provider),
              model: row.model,
              rating: row.rating,
              summary: row.summary,
              strengths: _decodeList(row.strengths),
              gaps: _decodeList(row.gaps),
              incorrectAssumptions: _decodeList(row.incorrectAssumptions),
              followUp: row.followUp,
              reviewedAt: row.reviewedAt,
            ),
        },
      );

  Future<void> saveAnswer({
    required String sessionId,
    required int step,
    required String content,
  }) async {
    await _db.transaction(() async {
      await (_db.delete(_db.interviewReviews)..where(
            (tbl) => tbl.sessionId.equals(sessionId) & tbl.step.equals(step),
          ))
          .go();
      await _db
          .into(_db.interviewMessages)
          .insertOnConflictUpdate(
            InterviewMessagesCompanion.insert(
              id: '$sessionId-$step',
              sessionId: sessionId,
              step: step,
              content: content,
            ),
          );
      await (_db.update(_db.interviewSessions)
            ..where((tbl) => tbl.id.equals(sessionId)))
          .write(InterviewSessionsCompanion(updatedAt: Value(DateTime.now())));
    });
  }

  Future<void> saveReview({
    required String sessionId,
    required int step,
    required InterviewReview review,
  }) async {
    await _db.transaction(() async {
      await _db
          .into(_db.interviewReviews)
          .insertOnConflictUpdate(
            InterviewReviewsCompanion.insert(
              sessionId: sessionId,
              step: step,
              provider: review.provider.storageValue,
              model: review.model,
              rating: review.rating,
              summary: review.summary,
              strengths: jsonEncode(review.strengths),
              gaps: jsonEncode(review.gaps),
              incorrectAssumptions: jsonEncode(review.incorrectAssumptions),
              followUp: review.followUp,
              reviewedAt: Value(review.reviewedAt),
            ),
          );
      await (_db.update(_db.interviewSessions)
            ..where((tbl) => tbl.id.equals(sessionId)))
          .write(InterviewSessionsCompanion(updatedAt: Value(DateTime.now())));
    });
  }
}

List<String> _decodeList(String value) =>
    (jsonDecode(value) as List).whereType<String>().toList(growable: false);
