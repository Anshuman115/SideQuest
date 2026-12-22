import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import '../progress/progress_repository.dart';
import '../quest/quest_screen.dart';
import '../ui/layout.dart';

class QuestRow extends ConsumerWidget {
  const QuestRow(this.quest, {super.key});
  final Quest quest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(learningRecordProvider).valueOrNull;
    final isAnswered = record?.latest(quest.id) != null;
    return LinkRow(
      title: quest.title,
      detail: quest.scene.story,
      status: isAnswered ? 'Answered' : null,
      onTap: () => openQuest(context, Lesson(quest, quest.scene)),
    );
  }
}
