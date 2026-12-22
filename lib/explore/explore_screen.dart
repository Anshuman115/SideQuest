import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/quest.dart';
import '../practice/practice_screen.dart';
import '../progress/progress_repository.dart';
import '../ui/layout.dart';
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Explore')),
    body: ValueListenableBuilder(
      valueListenable: _search,
      builder: (context, value, _) {
        final query = value.text.trim();
        return ReadingList(
          children: [
            Padding(
              padding: sideMargin,
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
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
    const Divider(indent: 20, endIndent: 20),
    const GroupTitle('Quests', top: 20),
    const SizedBox(height: 4),
    for (final domain in Domain.values) _DomainRow(domain),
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

class _DomainRow extends ConsumerWidget {
  const _DomainRow(this.domain);
  final Domain domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(learningRecordProvider).valueOrNull;
    final all = quests.where((quest) => quest.domain == domain);
    final answered = all
        .where((quest) => record?.latest(quest.id) != null)
        .length;
    return LinkRow(
      title: domain.label,
      status: answered == 0
          ? '${all.length} quests'
          : '$answered of ${all.length} answered',
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => DomainScreen(domain))),
    );
  }
}

class DomainScreen extends StatelessWidget {
  const DomainScreen(this.domain, {super.key});
  final Domain domain;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(titleSpacing: 0, title: Text(domain.label)),
    body: ReadingList(
      children: [
        for (final quest in quests)
          if (quest.domain == domain) QuestRow(quest),
      ],
    ),
  );
}
