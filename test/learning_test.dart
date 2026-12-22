import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/side_quest.dart';
import 'package:sidequest/learning/concept_state.dart';
import 'package:sidequest/learning/progress_repository.dart';
import 'package:sidequest/learning/rank_quests.dart';

import 'support.dart';

final _now = DateTime(2026, 7, 31);
DateTime _daysAgo(int days) => _now.subtract(Duration(days: days));

void main() {
  /// Two quests that share no concept, so each can be scored on its own.
  final first = quests.first;
  final second = quests.firstWhere(
    (quest) => !quest.concepts.any(first.concepts.contains),
  );

  ConceptStates known(SideQuest quest, ConceptState state) => {
    for (final concept in quest.concepts) concept.id: state,
  };

  List<SideQuest> rank(
    ConceptStates states, {
    Set<String> completed = const {},
  }) => rankQuests(
    quests: [first, second],
    states: states,
    completedIds: completed,
    now: _now,
  );

  group('ranking', () {
    test('a new idea comes before one just learned', () {
      final learned = ConceptState(correct: 2, lastSeen: _now);

      expect(rank(known(first, learned)), [second, first]);
      expect(rank(known(second, learned)), [first, second]);
    });

    test('a weak, forgotten idea comes before a strong, recent one', () {
      expect(
        rank({
          ...known(first, ConceptState(correct: 4, lastSeen: _now)),
          ...known(second, ConceptState(incorrect: 2, lastSeen: _daysAgo(20))),
        }),
        [second, first],
      );
    });

    test('a completed quest returns only when an idea is due', () {
      List<SideQuest> withReviewAt(DateTime at) => rank(
        known(first, ConceptState(correct: 1, nextReviewAt: at)),
        completed: {first.id, second.id},
      );

      expect(withReviewAt(_now.add(const Duration(days: 1))), isEmpty);
      expect(withReviewAt(_now), [first]);
    });
  });

  group('review schedule', () {
    int daysUntilReview(ConceptState state, {required bool correctly}) => state
        .answered(correctly: correctly, at: _now)
        .nextReviewAt!
        .difference(_now)
        .inDays;

    test('is longer the more often answers are right', () {
      expect(daysUntilReview(const ConceptState(), correctly: true), 7);
      expect(
        daysUntilReview(const ConceptState(correct: 1), correctly: false),
        3,
      );
      expect(daysUntilReview(const ConceptState(), correctly: false), 1);
    });
  });

  group('progress', () {
    test('answers add up across quests and visits', () async {
      final progress = ProgressRepository(openTestDatabase());
      final right = first.options.firstWhere((option) => option.isCorrect);
      final wrong = first.options.firstWhere((option) => !option.isCorrect);

      await progress.recordAnswer(first, wrong);
      await progress.recordAnswer(first, right);

      final states = await progress.watchConceptStates().first;
      expect(states.keys, {for (final concept in first.concepts) concept.id});
      for (final state in states.values) {
        expect((state.correct, state.incorrect), (1, 1));
      }
    });

    test('reopening a finished quest keeps it finished', () async {
      final progress = ProgressRepository(openTestDatabase());

      await progress.recordOpened(first.id);
      await progress.recordAnswer(first, first.options.first);
      await progress.recordOpened(first.id);

      final entry = (await progress.watchHistory().first).single;
      expect(entry.reopenCount, 1);
      expect(entry.isCompleted, isTrue);
    });
  });
}
