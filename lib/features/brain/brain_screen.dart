import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models.dart';
import '../../domain/recommendation_engine.dart';
import 'concept_detail_screen.dart';

String _stateLabel(ConceptState? state) {
  if (state == null || state.exposures == 0) return 'unknown';
  if (state.mastery >= .75) return 'strong';
  if (state.mastery >= .45) return 'comfortable';
  return 'developing';
}

class BrainScreen extends ConsumerWidget {
  const BrainScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concepts = ref.watch(conceptsProvider).valueOrNull ?? const [];
    final states = ref.watch(conceptStatesProvider).valueOrNull ?? const {};
    final encountered = concepts
        .where((c) => (states[c.id]?.exposures ?? 0) > 0)
        .toList();

    String headline;
    if (encountered.isEmpty) {
      headline = 'Open a SideQuest to start connecting ideas.';
    } else {
      final byCategory = <ConceptCategory, int>{};
      for (final c in encountered) {
        byCategory[c.category] = (byCategory[c.category] ?? 0) + 1;
      }
      final topCategory = byCategory.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
      headline =
          'Most of your recent ideas are about ${topCategory.label.toLowerCase()}.';
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        const Text(
          'Your idea map',
          style: TextStyle(
            fontSize: 34,
            height: 1.05,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Only ideas you have actually met appear here.',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withValues(alpha: .62),
          ),
        ),
        const SizedBox(height: 30),
        _BrainSummary(count: encountered.length, headline: headline),
        const SizedBox(height: 27),
        const Text(
          'Ideas you have met',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        if (encountered.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Open one quest to start building your map.'),
          )
        else
          ...encountered.map(
            (c) => _ConceptTile(
              concept: c,
              label: _stateLabel(states[c.id]),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConceptDetailScreen(concept: c),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Open another quest to connect an idea to a new problem.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: .5),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _BrainSummary extends StatelessWidget {
  const _BrainSummary({required this.count, required this.headline});
  final int count;
  final String headline;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF26341F),
          ),
          child: const Icon(Icons.hub, color: Color(0xFFC6F66A), size: 29),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count ideas met',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(headline, style: const TextStyle(color: Colors.white60)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ConceptTile extends StatelessWidget {
  const _ConceptTile({
    required this.concept,
    required this.label,
    required this.onTap,
  });
  final Concept concept;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = Color(concept.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFF191E1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: .07)),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      concept.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      concept.category.label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1,
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .42),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
