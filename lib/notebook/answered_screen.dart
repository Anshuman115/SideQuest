import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../progress/learning_record.dart';
import '../progress/progress_repository.dart';
import '../quest/quest_flow.dart';
import '../quest/quest_screen.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';

/// Every answer, newest first.
class AnsweredScreen extends ConsumerWidget {
  const AnsweredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(answersProvider).valueOrNull ?? const [];
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Answered')),
      body: ReadingWidth(
        child: ListView.separated(
          padding: const EdgeInsets.only(bottom: 32),
          itemCount: answers.length,
          separatorBuilder: (_, _) => const Divider(indent: 20, endIndent: 20),
          itemBuilder: (_, index) =>
              _AnswerRow(answers[answers.length - 1 - index]),
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow(this.answer);
  final Answer answer;

  @override
  Widget build(BuildContext context) {
    final lesson = lessons[answer.sceneId];
    final choice = lesson == null
        ? null
        : answerIn(lesson.scene, answer.choiceId);
    final verdict = answer.verdict;
    final text = context.text;
    return Semantics(
      button: lesson != null,
      child: InkWell(
        onTap: lesson == null ? null : () => openQuest(context, lesson),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                lesson?.quest.title ?? 'No longer in the app',
                style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
              ),
              if (lesson != null)
                Text(
                  choice?.text ?? 'The quest has changed since.',
                  style: text.bodySmall,
                ),
              Row(
                spacing: 4,
                children: [
                  Icon(
                    verdict.icon,
                    applyTextScaling: true,
                    size: 18,
                    color: verdict.color(context.colors),
                  ),
                  Text(
                    verdict.label,
                    style: text.bodyMedium!.copyWith(
                      color: verdict.color(context.colors),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
