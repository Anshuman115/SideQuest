import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/quest.dart';
import '../storage/database.dart';
import 'day.dart';
import 'learning_record.dart';

/// Replaced in tests, and by the app when the date changes.
final todayProvider = Provider<Day>((ref) => Day.of(DateTime.now()));

final progressRepositoryProvider = Provider(
  (ref) => ProgressRepository(ref.watch(databaseProvider)),
);

final answersProvider = StreamProvider<List<Answer>>(
  (ref) => ref.watch(progressRepositoryProvider).watchAnswers(),
);

final learningRecordProvider = Provider<AsyncValue<LearningRecord>>(
  (ref) => ref
      .watch(answersProvider)
      .whenData(
        (answers) => LearningRecord(
          quests: quests,
          answers: answers,
          today: ref.watch(todayProvider),
        ),
      ),
);

class ProgressRepository {
  const ProgressRepository(this._database);
  final SideQuestDatabase _database;

  Stream<List<Answer>> watchAnswers() =>
      (_database.select(_database.answers)
            ..orderBy([(row) => OrderingTerm(expression: row.id)]))
          .map(
            (row) => Answer(
              sceneId: row.sceneId,
              choiceId: row.choiceId,
              verdict: row.verdict,
              day: Day(row.day),
            ),
          )
          .watch();

  Future<void> add(String sceneId, Choice choice, Day today) => _database
      .into(_database.answers)
      .insert(
        AnswersCompanion.insert(
          sceneId: sceneId,
          choiceId: choice.id,
          verdict: choice.verdict,
          day: today.number,
        ),
      );
}
