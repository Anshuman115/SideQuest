import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../learning/concept_state.dart';
import '../learning/progress_repository.dart';
import '../quest/quest_screen.dart';
import '../saved/bookmark_repository.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';

enum _HistoryFilter {
  all('All'),
  completed('Completed'),
  due('Due'),
  saved('Saved');

  const _HistoryFilter(this.label);
  final String label;
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _HistoryFilter filter = _HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(questHistoryProvider).valueOrNull ?? const [];
    final states = ref.watch(conceptStatesProvider).valueOrNull ?? const {};
    final saved = ref.watch(bookmarkedIdsProvider).valueOrNull ?? const {};
    final now = DateTime.now();
    final cards = [
      for (final entry in entries)
        // History outlives the catalog, so an old quest may be gone.
        if (questsById[entry.questId] case final quest?)
          (quest: quest, entry: entry, due: quest.isDue(states, now)),
    ];
    final visible = cards
        .where(
          (card) => switch (filter) {
            _HistoryFilter.all => true,
            _HistoryFilter.completed => card.entry.isCompleted,
            _HistoryFilter.due => card.due,
            _HistoryFilter.saved => saved.contains(card.quest.id),
          },
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        const PageHeading(
          title: 'Your history',
          subtitle:
              'Every quest you have opened. Ones due for review are marked clearly.',
        ),
        const SizedBox(height: 18),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final value in _HistoryFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(value.label),
                    selected: filter == value,
                    onSelected: (_) => setState(() => filter = value),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (visible.isEmpty) const _EmptyHistory(),
        for (final (:quest, :entry, :due) in visible)
          QuestCard(
            quest: quest,
            onTap: () => QuestScreen.open(context, quest),
            icon: Icon(
              entry.isCompleted
                  ? Icons.check_circle
                  : Icons.visibility_outlined,
              color: due ? Palette.amber : Palette.lime,
            ),
            borderColor: due
                ? Palette.amber.withValues(alpha: .55)
                : Palette.lime.withValues(alpha: .28),
            status: quest.isQuarantined
                ? quest.state.label
                : due
                ? 'Due for review'
                : entry.isCompleted
                ? 'Completed · opened ${entry.reopenCount + 1} '
                      'time${entry.reopenCount == 0 ? '' : 's'}'
                : 'Opened · not answered yet',
          ),
      ],
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => Panel(
    padding: 22,
    radius: 18,
    child: Column(
      children: [
        const Icon(Icons.history, size: 34, color: Palette.lime),
        const SizedBox(height: 12),
        const Text(
          'Your discoveries will collect here.',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Open a SideQuest to add it to your history.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Palette.white(.58), height: 1.4),
        ),
      ],
    ),
  );
}
