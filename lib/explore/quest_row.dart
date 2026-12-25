import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import '../progress/progress_repository.dart';
import '../quest/quest_screen.dart';
import '../ui/layout.dart';

class QuestRow extends ConsumerWidget {
  const QuestRow(this.quest, {this.hasThumb = true, super.key});
  final Quest quest;

  /// Off where every row has the same topic.
  final bool hasThumb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(learningRecordProvider).valueOrNull;
    final isAnswered = record?.latest(quest.id) != null;
    return LinkRow(
      title: quest.title,
      detail: quest.scene.story,
      status: isAnswered ? 'Answered' : null,
      domain: hasThumb ? quest.domain : null,
      onTap: () => openQuest(context, Lesson(quest, quest.scene)),
    );
  }
}
