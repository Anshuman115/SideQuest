import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/concept.dart';
import '../explore/quest_row.dart';
import '../progress/learning_record.dart';
import '../progress/progress_repository.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';

Future<void> openConcept(BuildContext context, Concept concept) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => ConceptScreen(concept)));

class ConceptScreen extends ConsumerWidget {
  const ConceptScreen(this.concept, {super.key});
  final Concept concept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(learningRecordProvider).valueOrNull;
    final uses = quests.where(
      (quest) => quest.concept == concept || quest.related.contains(concept),
    );
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Idea')),
      body: ReadingList(
        children: [
          Semantics(
            header: true,
            child: Para(concept.name, style: context.text.titleLarge, top: 8),
          ),
          Para(concept.summary, top: 8),
          const GroupTitle('How it works'),
          Para(concept.how, top: 4),
          const GroupTitle('What to watch for', top: 20),
          Para(concept.avoid, top: 4),
          if (record?.progress(concept) case final progress?) ...[
            const GroupTitle('You'),
            Para(_inWords(progress, record!), top: 4),
          ],
          const GroupTitle('Quests'),
          const SizedBox(height: 4),
          for (final quest in uses) QuestRow(quest),
        ],
      ),
    );
  }

  static String _inWords(ConceptProgress progress, LearningRecord record) {
    final right = switch (progress.rightDays) {
      0 => 'Not right yet.',
      1 => 'Right on one day.',
      final days => 'Right on $days days.',
    };
    return '${progress.strength.label}. $right '
        'Comes back ${progress.due.seenFrom(record.today)}.';
  }
}
