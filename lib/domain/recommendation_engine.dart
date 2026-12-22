import 'models.dart';

class ConceptState {
  const ConceptState({
    this.exposures = 0,
    this.mastery = 0,
    this.lastSeen,
    this.nextReviewAt,
  });
  final int exposures;
  final double mastery;
  final DateTime? lastSeen;
  final DateTime? nextReviewAt;
}

/// A deterministic feed ranker. It deliberately favours weak and forgotten
/// concepts without exposing curriculum mechanics in the UI.
class RecommendationEngine {
  const RecommendationEngine();

  List<SideQuest> rank({
    required Iterable<SideQuest> candidates,
    required Map<String, ConceptState> conceptStates,
    required Set<String> completedQuestIds,
    required DateTime now,
  }) {
    final ranked =
        candidates
            .where(
              (quest) =>
                  _shouldShow(quest, conceptStates, completedQuestIds, now),
            )
            .toList()
          ..sort(
            (a, b) => _score(
              b,
              conceptStates,
              now,
            ).compareTo(_score(a, conceptStates, now)),
          );
    return ranked;
  }

  bool _shouldShow(
    SideQuest quest,
    Map<String, ConceptState> states,
    Set<String> completed,
    DateTime now,
  ) {
    if (!completed.contains(quest.id)) return true;
    return quest.concepts.any((id) {
      final reviewAt = states[id]?.nextReviewAt;
      return reviewAt != null && !reviewAt.isAfter(now);
    });
  }

  double _score(
    SideQuest quest,
    Map<String, ConceptState> states,
    DateTime now,
  ) {
    var score = 0.0;
    for (final id in quest.concepts) {
      final state = states[id] ?? const ConceptState();
      score += state.exposures == 0 ? 3 : 0.5;
      score += (1 - state.mastery) * 2;
      if (state.lastSeen != null) {
        final age = now.difference(state.lastSeen!).inDays;
        score += age.clamp(0, 14) / 7;
        if (age < 2) score -= 2.5;
      }
    }
    return score / quest.concepts.length;
  }
}
