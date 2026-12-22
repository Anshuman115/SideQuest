import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/concept.dart';
import '../learning/progress_repository.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'quest_screen.dart';

class ConceptScreen extends ConsumerWidget {
  const ConceptScreen({super.key, required this.concept});
  final Concept concept;

  static Future<void> open(BuildContext context, Concept concept) =>
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ConceptScreen(concept: concept)),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(conceptStatesProvider).valueOrNull?[concept.id];
    final color = Color(concept.color);
    return Scaffold(
      appBar: AppBar(title: const Text('Concept')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionLabel(concept.category.label.toUpperCase(), color: color),
          const SizedBox(height: 8),
          Text(
            concept.name,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.3,
            ),
          ),
          const SizedBox(height: 18),
          AccentPanel(
            label: 'SHORT VERSION',
            accent: color,
            child: Prose(concept.definition, size: 14),
          ),
          const SizedBox(height: 12),
          AccentPanel(
            label: 'SIMPLE VERSION',
            accent: color,
            child: Prose(concept.eli5Definition, size: 14),
          ),
          const SizedBox(height: 12),
          ExpandableAccentPanel(
            label: 'HOW IT WORKS',
            accent: color,
            child: Prose(concept.technicalDefinition, size: 14),
          ),
          const SizedBox(height: 32),
          const Text(
            'Your progress',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            state == null
                ? 'You have not met this one yet.'
                : 'Seen ${state.exposures} times · '
                      '${(state.mastery * 100).round()}% answer accuracy',
            style: TextStyle(color: Palette.white(.65)),
          ),
          const SizedBox(height: 22),
          const SectionLabel('WHY IT MATTERS'),
          const SizedBox(height: 8),
          ...concept.whyItExists.map(Bullet.new),
          const SizedBox(height: 20),
          const SectionLabel('IN PRACTICE', color: Palette.sky),
          const SizedBox(height: 8),
          ...concept.examples.map(Bullet.new),
          const SizedBox(height: 20),
          AccentPanel(
            label: 'WHEN TO AVOID IT',
            accent: Palette.pink,
            child: Prose(concept.whenNotToUse, size: 14),
          ),
          const SizedBox(height: 32),
          const SectionLabel('RELATED QUESTS'),
          const SizedBox(height: 8),
          for (final quest in visibleQuests)
            if (quest.concepts.contains(concept))
              RelatedQuestTile(
                quest: quest,
                onTap: () => QuestScreen.open(context, quest),
              ),
        ],
      ),
    );
  }
}
