import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/side_quest.dart';
import '../learning/concept_state.dart';
import '../learning/progress_repository.dart';
import '../learning/quest_attempt.dart';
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
    quests: visibleQuests,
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
  final today = [
    for (final id in plan)
      if (questsById[id] case final quest? when !quest.isQuarantined) quest,
  ];
  final position = await repository.position();
  final justAnswered = history.any(
    (entry) =>
        entry.questId == position &&
        DateUtils.isSameDay(entry.completedAt, now),
  );
  final last = justAnswered ? questsById[position] : null;
  final reasons = {
    for (final quest in today) quest: 'Today',
    // Ranking drops an answered quest, but its result may still be on screen.
    if (last != null && !last.isQuarantined && !today.contains(last))
      last: 'Answered',
  };
  for (final quest in ranked) {
    reasons.putIfAbsent(quest, () => _reason(quest, states, now));
  }
  final attempts = await ref
      .read(progressRepositoryProvider)
      .attempts(reasons.keys, now);
  final cards = [
    for (final MapEntry(key: quest, value: reason) in reasons.entries)
      FeedCard(quest, reason, attempts[quest.id]!),
  ];
  final start = cards.indexWhere((card) => card.quest.id == position);
  return Feed(
    openedAt: now,
    today: today,
    cards: cards,
    startIndex: start < 0 ? 0 : start,
  );
});

class FeedCard {
  const FeedCard(this.quest, this.reason, this.attempt);
  final SideQuest quest;

  /// Why the quest is in the feed, in words the user sees.
  final String reason;

  /// Where the user was when the feed opened.
  final QuestAttempt attempt;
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
