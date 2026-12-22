import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import '../notebook/bookmarks.dart';
import '../ui/facts.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import 'quest_flow.dart';

/// Save, and read the story again once it is no longer on screen.
class QuestActions extends ConsumerWidget {
  const QuestActions(this.lesson, {super.key});
  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = lesson.quest.id;
    final isSaved = ref.watch(bookmarksProvider).valueOrNull?.contains(id);
    final stage = ref.watch(
      questFlowProvider(
        lesson.scene.id,
      ).select((flow) => flow.valueOrNull?.stage),
    );
    final scene = switch (stage) {
      null || Stage.decide || Stage.twist => null,
      Stage.result || Stage.best || Stage.why => lesson.scene,
      Stage.twistResult => lesson.quest.twist,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (scene != null)
          TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => _StorySheet(scene),
            ),
            child: const Text('Story'),
          ),
        IconButton(
          tooltip: isSaved ?? false ? 'Remove from saved' : 'Save this quest',
          isSelected: isSaved ?? false,
          icon: const Icon(Icons.bookmark_outline),
          selectedIcon: const Icon(Icons.bookmark),
          onPressed: isSaved == null
              ? null
              : () => ref.read(bookmarkRepositoryProvider).toggle(id),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _StorySheet extends StatelessWidget {
  const _StorySheet(this.scene);
  final Scene scene;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
    child: ReadingWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(scene.story, style: context.text.bodyLarge),
          Facts(scene.facts),
          const SizedBox(height: 20),
          Text(scene.question, style: context.text.titleMedium),
        ],
      ),
    ),
  );
}
