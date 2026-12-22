import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/quest_editorial.dart';
import '../../domain/models.dart';
import '../quest/quest_screen.dart';

class ConceptDetailScreen extends ConsumerWidget {
  const ConceptDetailScreen({super.key, required this.concept});
  final Concept concept;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(conceptStatesProvider).valueOrNull?[concept.id];
    final relatedQuests =
        (ref.watch(sideQuestsProvider).valueOrNull ?? const <SideQuest>[])
            .where((quest) => quest.concepts.contains(concept.id))
            .toList();
    final color = Color(concept.color);
    return Scaffold(
      appBar: AppBar(title: const Text('Concept')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            concept.category.label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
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
          _Block(
            label: 'SHORT VERSION',
            text: concept.definition,
            color: color,
          ),
          _Block(
            label: 'SIMPLE VERSION',
            text: concept.eli5Definition,
            color: color,
          ),
          _ExpandableBlock(
            label: 'HOW IT WORKS',
            text: concept.technicalDefinition,
            color: color,
          ),
          const SizedBox(height: 20),
          Text(
            'Your progress',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            state == null
                ? 'You have not met this one yet.'
                : 'Seen ${state.exposures} times · ${(state.mastery * 100).round()}% answer accuracy',
            style: TextStyle(color: Colors.white.withValues(alpha: .65)),
          ),
          const SizedBox(height: 22),
          const Text(
            'WHY IT MATTERS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              color: Color(0xFFC6F66A),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...concept.whyItExists.map(
            (value) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('• $value'),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'IN PRACTICE',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              color: Color(0xFF9DD8FF),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...concept.examples.map(
            (value) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('• $value'),
            ),
          ),
          if (concept.whenNotToUse != null) ...[
            const SizedBox(height: 20),
            _Block(
              label: 'WHEN TO AVOID IT',
              text: concept.whenNotToUse!,
              color: const Color(0xFFFF8FAB),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'RELATED QUESTS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.1,
              color: Color(0xFFC6F66A),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...relatedQuests.map(
            (quest) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                questLead(quest),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(quest.title, maxLines: 1),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => QuestScreen(quest: quest)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.label, required this.text, required this.color});
  final String label, text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(16),
      border: Border(left: BorderSide(color: color, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: TextStyle(
            height: 1.42,
            color: Colors.white.withValues(alpha: .82),
          ),
        ),
      ],
    ),
  );
}

class _ExpandableBlock extends StatelessWidget {
  const _ExpandableBlock({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(16),
      border: Border(left: BorderSide(color: color, width: 3)),
    ),
    child: ExpansionTile(
      title: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: color,
        ),
      ),
      iconColor: color,
      collapsedIconColor: color,
      shape: const Border(),
      collapsedShape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(
          text,
          style: TextStyle(
            height: 1.42,
            color: Colors.white.withValues(alpha: .82),
          ),
        ),
      ],
    ),
  );
}
