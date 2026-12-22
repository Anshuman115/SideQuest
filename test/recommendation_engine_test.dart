import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/domain/models.dart';
import 'package:sidequest/domain/recommendation_engine.dart';

SideQuest _quest(String id, List<String> concepts) => SideQuest(
  id: id,
  slug: id,
  eyebrow: 'TEST · 3 MIN',
  title: id,
  hook: 'hook',
  question: 'question',
  estimate: '3 min',
  estimatedSeconds: 180,
  difficulty: 2,
  options: const [QuestOption('a', true, 'because', id: 'opt', position: 0)],
  answer: 'answer',
  eli5: 'eli5',
  engineering: 'engineering',
  concepts: concepts,
  scaleTwist: 'twist',
  tradeoff: 'tradeoff',
  status: VerificationStatus.hypothetical,
  sources: const [],
);

void main() {
  test('favours concepts due for review over recently seen concepts', () {
    const engine = RecommendationEngine();
    final quests = [
      _quest('mastered-and-recent', ['idempotency']),
      _quest('weak-and-overdue', ['kafka']),
    ];
    final result = engine.rank(
      candidates: quests,
      completedQuestIds: const {},
      now: DateTime(2026, 7, 28),
      conceptStates: {
        'idempotency': ConceptState(
          exposures: 2,
          mastery: .8,
          lastSeen: DateTime(2026, 7, 28),
        ),
        'kafka': ConceptState(
          exposures: 1,
          mastery: .1,
          lastSeen: DateTime(2026, 7, 5),
        ),
      },
    );
    expect(result.first.id, 'weak-and-overdue');
  });

  test('resurfaces a completed quest when one of its concepts is due', () {
    const engine = RecommendationEngine();
    final now = DateTime(2026, 7, 31);
    final quest = _quest('due-quest', ['kafka']);
    final completed = {quest.id};
    final result = engine.rank(
      candidates: [quest],
      completedQuestIds: completed,
      now: now,
      conceptStates: {
        for (final id in quest.concepts)
          id: ConceptState(nextReviewAt: now.subtract(const Duration(days: 1))),
      },
    );
    expect(result, [quest]);
  });
}
