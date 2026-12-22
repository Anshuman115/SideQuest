import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../quest/quest_screen.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'bookmark_repository.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(bookmarkedIdsProvider).valueOrNull ?? const {};
    if (ids.isEmpty) return const _NothingSaved();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        const Text(
          'Saved quests',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 20),
        for (final quest in quests)
          if (ids.contains(quest.id))
            QuestCard(
              quest: quest,
              onTap: () => QuestScreen.open(context, quest),
            ),
      ],
    );
  }
}

class _NothingSaved extends StatelessWidget {
  const _NothingSaved();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bookmarks_outlined, size: 44, color: Palette.lime),
          const SizedBox(height: 16),
          const Text(
            'Saved quests',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Save a quest when you want to return to it later.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Palette.white(.6), height: 1.4),
          ),
        ],
      ),
    ),
  );
}
