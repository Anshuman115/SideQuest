import 'package:flutter/material.dart';

import '../content/catalog.dart';
import '../content/side_quest.dart';
import '../quest/quest_screen.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _accents = [
    Palette.lime,
    Palette.sky,
    Palette.amber,
    Palette.violet,
    Palette.pink,
    Palette.teal,
  ];
  static final _topics = {for (final quest in visibleQuests) quest.topic};
  String query = '';

  /// Null shows every topic.
  String? topic;

  @override
  Widget build(BuildContext context) {
    final matches = visibleQuests.where(_matches).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Quest library')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          const Text(
            'Pick a real system failure.',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            '${matches.length} of ${visibleQuests.length} quests',
            style: TextStyle(color: Palette.white(.58)),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (value) =>
                setState(() => query = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              hintText: 'Search by problem or idea',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final value in [null, ..._topics])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(value ?? 'All'),
                      selected: topic == value,
                      onSelected: (_) => setState(() => topic = value),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text('No matching quests. Try a shorter search.'),
            ),
          for (final (index, quest) in matches.indexed)
            _LibraryCard(
              quest: quest,
              accent: _accents[index % _accents.length],
            ),
        ],
      ),
    );
  }

  bool _matches(SideQuest quest) {
    if (topic != null && quest.topic != topic) return false;
    final searchable = [
      quest.title,
      quest.hook,
      for (final concept in quest.concepts) ...[concept.id, concept.name],
    ];
    return searchable.join(' ').toLowerCase().contains(query);
  }
}

class _LibraryCard extends StatelessWidget {
  const _LibraryCard({required this.quest, required this.accent});
  final SideQuest quest;
  final Color accent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TapPanel(
      onTap: () => QuestScreen.open(context, quest),
      padding: 18,
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(quest.eyebrow, color: accent, size: 10),
          const SizedBox(height: 13),
          SectionLabel('SYSTEM PRESSURE', color: accent, size: 10),
          const SizedBox(height: 6),
          Text(
            quest.lead,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 21,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 12),
          SectionLabel('INTERVIEW PROMPT', color: Palette.white(.62), size: 10),
          const SizedBox(height: 4),
          Text(
            quest.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              color: Palette.white(.62),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Flexible(
                child: Text(
                  '${quest.state.label} · ${quest.estimate}',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward, size: 16),
            ],
          ),
        ],
      ),
    ),
  );
}
