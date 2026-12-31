import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../concept/concept_screen.dart';
import '../content/catalog.dart';
import '../content/concept.dart';
import '../content/quest.dart';
import '../progress/learning_record.dart';
import '../progress/progress_repository.dart';
import '../quest/quest_screen.dart';
import '../settings/settings_screen.dart';
import '../today/plan.dart';
import '../ui/cover.dart';
import '../ui/cover_page.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import 'answered_screen.dart';
import 'bookmarks.dart';
import 'saved_screen.dart';

/// The Progress tab: how well each idea is known, and what comes back when.
class NotebookScreen extends ConsumerWidget {
  const NotebookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(learningRecordProvider).valueOrNull;
    final saved = ref.watch(bookmarksProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: record == null
          ? const SizedBox.expand()
          : ReadingList(
              children: [
                if (record.answers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: CoverCard(
                      domain: Domain.data,
                      artSize: 112,
                      below: [
                        CoverText(
                          'Nothing here yet. Every idea you meet is kept here, '
                          'with how well you know it.',
                          style: context.text.titleMedium,
                        ),
                      ],
                    ),
                  )
                else ...[
                  _Due(record),
                  for (final strength in Strength.values)
                    ..._ideas(context, strength, record),
                  const GroupTitle('Quests'),
                  const SizedBox(height: 10),
                  LinkRow(
                    title: 'Answered',
                    status: '${record.answers.length}',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AnsweredScreen()),
                    ),
                  ),
                ],
                if (saved.isNotEmpty || record.answers.isNotEmpty)
                  LinkRow(
                    title: 'Saved',
                    status: '${saved.length}',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SavedScreen()),
                    ),
                  ),
              ],
            ),
    );
  }

  static List<Widget> _ideas(
    BuildContext context,
    Strength strength,
    LearningRecord record,
  ) {
    final ideas = [
      for (final concept in record.concepts)
        if (record.progress(concept)!.strength == strength) concept,
    ]..sort((a, b) => a.name.compareTo(b.name));
    if (ideas.isEmpty) return const [];
    return [
      GroupTitle(strength.label),
      Para(strength.meaning, style: context.text.bodySmall, top: 2),
      const SizedBox(height: 4),
      for (final concept in ideas) _IdeaRow(concept, record),
    ];
  }
}

class _Due extends StatelessWidget {
  const _Due(this.record);
  final LearningRecord record;

  @override
  Widget build(BuildContext context) {
    final due = dueConcepts(record);
    if (due.isEmpty) {
      return switch (nextReviewDay(record)) {
        null => const SizedBox.shrink(),
        final day => Para(
          'Nothing to review. The next one comes back '
          '${day.seenFrom(record.today)}.',
          top: 8,
        ),
      };
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: CoverCard(
        domain: domainOf(due.first),
        beside: CoverText(
          due.length == 1
              ? 'One idea is ready for review.'
              : '${due.length} ideas are ready for review.',
          style: context.text.titleLarge,
        ),
        below: [
          FilledButton(
            onPressed: () =>
                openQuest(context, reviewLesson(due.first, quests, record)),
            child: const Text('Review one'),
          ),
        ],
      ),
    );
  }
}

class _IdeaRow extends StatelessWidget {
  const _IdeaRow(this.concept, this.record);
  final Concept concept;
  final LearningRecord record;

  @override
  Widget build(BuildContext context) => LinkRow(
    title: concept.name,
    domain: domainOf(concept),
    detail: record.isDue(concept)
        ? 'Ready for review'
        : 'Comes back '
              '${record.progress(concept)!.due.seenFrom(record.today)}',
    onTap: () => openConcept(context, concept),
  );
}
