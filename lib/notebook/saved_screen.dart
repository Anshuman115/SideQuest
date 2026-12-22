import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../explore/quest_row.dart';
import '../ui/layout.dart';
import 'bookmarks.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(bookmarksProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Saved')),
      body: ReadingList(
        children: [
          if (saved.isEmpty)
            const Para(
              'Nothing saved. Use the bookmark on a quest to keep it here.',
              top: 8,
            ),
          for (final id in saved)
            if (lessons[id] case final lesson?)
              QuestRow(lesson.quest)
            else
              const LinkRow(title: 'No longer in the app', onTap: null),
        ],
      ),
    );
  }
}
