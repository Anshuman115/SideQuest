import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import '../ui/cover.dart';
import 'quest_flow.dart';

/// Gives a quest the colors of its topic, and an outcome those of its verdict.
class QuestCover extends ConsumerWidget {
  const QuestCover({required this.lesson, required this.child, super.key});
  final Lesson? lesson;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = this.lesson;
    if (lesson == null) return CoverTheme(domain: null, child: child);
    final flow = ref.watch(questFlowProvider(lesson.scene.id)).valueOrNull;
    final shown = switch (flow?.stage) {
      Stage.result => flow!.answer,
      Stage.best => lesson.scene.best,
      Stage.twistResult => flow!.twistAnswer,
      _ => null,
    };
    return CoverTheme(
      domain: lesson.quest.domain,
      verdict: shown?.id == dontKnow.id ? null : shown?.verdict,
      child: child,
    );
  }
}
