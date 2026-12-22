import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/concept.dart';
import '../learning/progress_repository.dart';
import '../quest/concept_screen.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';

class IdeasScreen extends ConsumerWidget {
  const IdeasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final states = ref.watch(conceptStatesProvider).valueOrNull ?? const {};
    final met = [
      for (final concept in concepts)
        if (states[concept.id] case final state? when state.isMet)
          (concept: concept, label: state.label),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        const PageHeading(
          title: 'Your idea map',
          subtitle: 'Only ideas you have actually met appear here.',
        ),
        const SizedBox(height: 30),
        _Summary(met: [for (final idea in met) idea.concept]),
        const SizedBox(height: 27),
        const Text(
          'Ideas you have met',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        if (met.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Open one quest to start building your map.'),
          ),
        for (final (:concept, :label) in met)
          _IdeaTile(concept: concept, label: label),
        const SizedBox(height: 16),
        Text(
          'Open another quest to connect an idea to a new problem.',
          style: TextStyle(color: Palette.white(.5), height: 1.4),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.met});
  final List<Concept> met;

  @override
  Widget build(BuildContext context) => Panel(
    padding: 18,
    radius: 20,
    child: Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Palette.limeSelected,
          ),
          child: const Icon(Icons.hub, color: Palette.lime, size: 29),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${met.length} ideas met',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(_headline, style: const TextStyle(color: Colors.white60)),
            ],
          ),
        ),
      ],
    ),
  );

  String get _headline {
    if (met.isEmpty) return 'Open a SideQuest to start connecting ideas.';
    final counts = <ConceptCategory, int>{};
    for (final concept in met) {
      counts.update(concept.category, (count) => count + 1, ifAbsent: () => 1);
    }
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    return 'Most of your recent ideas are about ${top.label.toLowerCase()}.';
  }
}

class _IdeaTile extends StatelessWidget {
  const _IdeaTile({required this.concept, required this.label});
  final Concept concept;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Color(concept.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TapPanel(
        onTap: () => ConceptScreen.open(context, concept),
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
                  SectionLabel(
                    concept.category.label.toUpperCase(),
                    color: color,
                    size: 10,
                  ),
                ],
              ),
            ),
            Text(
              label,
              style: TextStyle(color: Palette.white(.42), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
