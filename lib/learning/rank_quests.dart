import '../content/side_quest.dart';
import 'concept_state.dart';

/// Orders quests by how useful they are now, favouring new, weak and
/// forgotten concepts. A completed quest returns only when one of its
/// concepts is due.
List<SideQuest> rankQuests({
  required Iterable<SideQuest> quests,
  required ConceptStates states,
  required Set<String> completedIds,
  required DateTime now,
}) =>
    quests
        .where(
          (quest) =>
              !completedIds.contains(quest.id) || quest.isDue(states, now),
        )
        .toList()
      ..sort(
        (a, b) => _score(b, states, now).compareTo(_score(a, states, now)),
      );

double _score(SideQuest quest, ConceptStates states, DateTime now) {
  var score = 0.0;
  for (final concept in quest.concepts) {
    final state = states[concept.id] ?? const ConceptState();
    score += state.isMet ? 0.5 : 3;
    score += (1 - state.mastery) * 2;
    if (state.lastSeen != null) {
      final daysAgo = now.difference(state.lastSeen!).inDays;
      score += daysAgo.clamp(0, 14) / 7;
      if (daysAgo < 2) score -= 2.5;
    }
  }
  return score / quest.concepts.length;
}
