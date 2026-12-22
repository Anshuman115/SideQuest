import '../content/side_quest.dart';

/// Concept ID to what the learner has shown about it. A concept they have not
/// met has no entry.
typedef ConceptStates = Map<String, ConceptState>;

class ConceptState {
  const ConceptState({
    this.correct = 0,
    this.incorrect = 0,
    this.lastSeen,
    this.nextReviewAt,
  });

  final int correct;
  final int incorrect;
  final DateTime? lastSeen;
  final DateTime? nextReviewAt;

  int get exposures => correct + incorrect;
  double get mastery => exposures == 0 ? 0 : correct / exposures;
  bool get isMet => exposures > 0;
  bool get isWeak => isMet && mastery < .45;

  String get label => isWeak
      ? 'developing'
      : mastery < .75
      ? 'comfortable'
      : 'strong';

  bool isDue(DateTime now) =>
      nextReviewAt != null && !nextReviewAt!.isAfter(now);

  ConceptState answered({required bool correctly, required DateTime at}) {
    final right = correct + (correctly ? 1 : 0);
    final wrong = incorrect + (correctly ? 0 : 1);
    final mastery = right / (right + wrong);
    final daysUntilReview = mastery > .7 ? 7 : (mastery > .4 ? 3 : 1);
    return ConceptState(
      correct: right,
      incorrect: wrong,
      lastSeen: at,
      nextReviewAt: at.add(Duration(days: daysUntilReview)),
    );
  }
}

extension QuestReview on SideQuest {
  bool isDue(ConceptStates states, DateTime now) =>
      !isQuarantined &&
      concepts.any((concept) => states[concept.id]?.isDue(now) ?? false);
}
