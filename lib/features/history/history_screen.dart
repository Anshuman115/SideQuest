import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/quest_editorial.dart';
import '../../domain/models.dart';

enum _HistoryFilter { all, completed, needsReview, bookmarked }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, required this.onOpen});
  final ValueChanged<SideQuest> onOpen;
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _HistoryFilter filter = _HistoryFilter.all;
  @override
  Widget build(BuildContext context) {
    final entries =
        ref.watch(questHistoryProvider).valueOrNull ??
        const <QuestHistoryEntry>[];
    final quests =
        ref.watch(sideQuestsProvider).valueOrNull ?? const <SideQuest>[];
    final states = ref.watch(conceptStatesProvider).valueOrNull ?? const {};
    final bookmarked =
        ref.watch(bookmarkedIdsProvider).valueOrNull ?? const <String>{};
    final byId = {for (final quest in quests) quest.id: quest};
    final history = entries
        .where((entry) => byId.containsKey(entry.sidequestId))
        .where((entry) {
          final quest = byId[entry.sidequestId]!;
          final needsReview = quest.concepts.any((id) {
            final reviewAt = states[id]?.nextReviewAt;
            return reviewAt != null && !reviewAt.isAfter(DateTime.now());
          });
          return switch (filter) {
            _HistoryFilter.all => true,
            _HistoryFilter.completed => entry.isCompleted,
            _HistoryFilter.needsReview => needsReview,
            _HistoryFilter.bookmarked => bookmarked.contains(entry.sidequestId),
          };
        })
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        const Text(
          'Your history',
          style: TextStyle(
            fontSize: 34,
            height: 1.05,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Every quest you have opened. Ones due for review are marked clearly.',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withValues(alpha: .62),
          ),
        ),
        const SizedBox(height: 18),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _HistoryFilter.values
                .map(
                  (value) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_label(value)),
                      selected: filter == value,
                      onSelected: (_) => setState(() => filter = value),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 20),
        if (history.isEmpty)
          const _EmptyHistory()
        else
          ...history.map((entry) {
            final quest = byId[entry.sidequestId]!;
            final reviewAt = quest.concepts
                .map((id) => states[id]?.nextReviewAt)
                .whereType<DateTime>()
                .any((date) => !date.isAfter(DateTime.now()));
            return _HistoryCard(
              quest: quest,
              entry: entry,
              due: reviewAt,
              onTap: () => widget.onOpen(quest),
            );
          }),
      ],
    );
  }

  String _label(_HistoryFilter value) => switch (value) {
    _HistoryFilter.all => 'All',
    _HistoryFilter.completed => 'Completed',
    _HistoryFilter.needsReview => 'Needs review',
    _HistoryFilter.bookmarked => 'Saved',
  };
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        const Icon(Icons.history, size: 34, color: Color(0xFFC6F66A)),
        const SizedBox(height: 12),
        const Text(
          'Your discoveries will collect here.',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Open a SideQuest to add it to your history.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: .58),
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.quest,
    required this.entry,
    required this.due,
    required this.onTap,
  });
  final SideQuest quest;
  final QuestHistoryEntry entry;
  final bool due;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF191E1A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: due
                ? const Color(0xFFFFBF69).withValues(alpha: .55)
                : const Color(0xFFC6F66A).withValues(alpha: .28),
          ),
        ),
        child: Row(
          children: [
            Icon(
              entry.isCompleted
                  ? Icons.check_circle
                  : Icons.visibility_outlined,
              color: due ? const Color(0xFFFFBF69) : const Color(0xFFC6F66A),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quest.eyebrow,
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 1,
                      color: Color(0xFFC6F66A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    questLead(quest),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quest.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: .56),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    due
                        ? 'Due for review'
                        : entry.isCompleted
                        ? 'Completed · opened ${entry.reopenCount + 1} time${entry.reopenCount == 0 ? '' : 's'}'
                        : 'Opened · not answered yet',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: .52),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 15),
          ],
        ),
      ),
    ),
  );
}
