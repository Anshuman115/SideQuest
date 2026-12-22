import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/side_quest.dart';
import '../learning/concept_state.dart';
import '../learning/progress_repository.dart';
import '../learning/rank_quests.dart';
import 'feed_repository.dart';

const _questsPerDay = 3;

/// Built once each time Discover opens. It must not follow progress live,
/// because answering a quest would then remove the card being read.
final feedProvider = FutureProvider.autoDispose<Feed>((ref) async {
  final repository = ref.watch(feedRepositoryProvider);
  final now = DateTime.now();
  final states = await ref.read(conceptStatesProvider.future);
  final history = await ref.read(questHistoryProvider.future);
  final ranked = rankQuests(
    quests: quests,
    states: states,
    completedIds: {
      for (final entry in history)
        if (entry.isCompleted) entry.questId,
    },
    now: now,
  );
  final plan = await repository.dailyPlan(
    now,
    choose: () => ranked.take(_questsPerDay).map((quest) => quest.id),
  );
  final today = [for (final id in plan) ?questsById[id]];
  final cards = [
    for (final quest in today) FeedCard(quest, 'Today'),
    for (final quest in ranked)
      if (!today.contains(quest)) FeedCard(quest, _reason(quest, states, now)),
  ];
  final position = await repository.position();
  final start = cards.indexWhere((card) => card.quest.id == position);
  return Feed(
    openedAt: now,
    today: today,
    cards: cards,
    startIndex: start < 0 ? 0 : start,
  );
});

class FeedCard {
  const FeedCard(this.quest, this.reason);
  final SideQuest quest;

  /// Why the quest is in the feed, in words the user sees.
  final String reason;
}

class Feed {
  const Feed({
    required this.openedAt,
    required this.today,
    required this.cards,
    required this.startIndex,
  });

  final DateTime openedAt;
  final List<SideQuest> today;

  /// Today's plan first, then everything else worth showing.
  final List<FeedCard> cards;
  final int startIndex;

  /// How many of today's quests were answered today. A quest that is back for
  /// review was also completed on an earlier day, which does not count.
  int doneToday(List<QuestHistoryEntry> history) {
    final midnight = DateTime(openedAt.year, openedAt.month, openedAt.day);
    final todayIds = {for (final quest in today) quest.id};
    return history
        .where(
          (entry) =>
              todayIds.contains(entry.questId) &&
              !(entry.completedAt?.isBefore(midnight) ?? true),
        )
        .length;
  }
}

String _reason(SideQuest quest, ConceptStates states, DateTime now) {
  if (quest.isDue(states, now)) return 'Due review';
  final known = quest.concepts.map((concept) => states[concept.id]).nonNulls;
  if (known.any((state) => state.isWeak)) return 'Weak spot';
  return known.any((state) => state.isMet) ? 'Next up' : 'New idea';
}
