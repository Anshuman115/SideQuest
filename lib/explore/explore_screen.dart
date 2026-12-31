import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/quest.dart';
import '../practice/practice_screen.dart';
import '../progress/progress_repository.dart';
import '../ui/cover.dart';
import '../ui/cover_page.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import 'quest_row.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WritingPage(
    appBar: AppBar(title: const Text('Explore')),
    body: ValueListenableBuilder(
      valueListenable: _search,
      builder: (context, value, _) {
        final query = value.text.trim();
        return ReadingList(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: InputDecoration(
                  hintText: 'Search quests and ideas',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: _search.clear,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...query.isEmpty ? _topics(context) : _results(query),
          ],
        );
      },
    ),
  );

  List<Widget> _topics(BuildContext context) => [
    LinkRow(
      title: 'Practice a design',
      detail: 'Design a whole product in five short parts',
      leading: Icons.edit_outlined,
      onTap: () => openPractice(context),
    ),
    GroupTitle('${quests.length} quests, two questions each', top: 12),
    const SizedBox(height: 10),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _TopicGrid(isStacked: context.hasLargeText),
    ),
  ];

  List<Widget> _results(String query) {
    final found = _find(query);
    return [
      if (found.isEmpty) Para('Nothing matches "$query".', top: 8),
      for (final quest in found) QuestRow(quest),
    ];
  }

  /// Quests that contain every word of [query].
  static List<Quest> _find(String query) {
    final words = query.toLowerCase().split(RegExp(r'\s+'));
    return quests.where((quest) {
      final text = [
        quest.title,
        quest.domain.label,
        quest.scene.story,
        quest.concept.name,
        for (final concept in quest.related) concept.name,
      ].join(' ').toLowerCase();
      return words.every(text.contains);
    }).toList();
  }
}

/// The first topic across the full width, the others in pairs.
class _TopicGrid extends StatelessWidget {
  const _TopicGrid({required this.isStacked});
  final bool isStacked;

  @override
  Widget build(BuildContext context) {
    const topics = Domain.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (isStacked)
          for (final topic in topics) _TopicCard(topic, isWide: true)
        else ...[
          _TopicCard(topics.first, isWide: true),
          for (var i = 1; i < topics.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Expanded(child: _TopicCard(topics[i])),
                  Expanded(child: _TopicCard(topics[i + 1])),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _TopicCard extends ConsumerWidget {
  const _TopicCard(this.domain, {this.isWide = false});
  final Domain domain;
  final bool isWide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        CoverText(domain.label, style: context.text.titleMedium),
        CoverText(_answered(ref, domain), style: context.text.bodyMedium),
      ],
    );
    return Semantics(
      button: true,
      child: CoverCard(
        domain: domain,
        artSize: isWide ? 112 : 76,
        beside: isWide ? words : null,
        below: isWide ? const [] : [words],
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => DomainScreen(domain))),
      ),
    );
  }
}

String _answered(WidgetRef ref, Domain domain) {
  final record = ref.watch(learningRecordProvider).valueOrNull;
  final all = quests.where((quest) => quest.domain == domain);
  final answered = all.where((quest) => record?.latest(quest.id) != null);
  return answered.isEmpty
      ? '${all.length} quests'
      : '${answered.length} of ${all.length} answered';
}

class DomainScreen extends ConsumerWidget {
  const DomainScreen(this.domain, {super.key});
  final Domain domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CoverTheme(
    domain: domain,
    child: Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Text(domain.label)),
      body: CoverPage(
        beside: CoverText(
          _answered(ref, domain),
          style: context.text.headlineSmall,
        ),
        top: const [],
        sheet: [
          for (final quest in quests)
            if (quest.domain == domain) QuestRow(quest, hasThumb: false),
        ],
      ),
    ),
  );
}
