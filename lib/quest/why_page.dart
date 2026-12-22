import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../concept/concept_screen.dart';
import '../content/quest.dart';
import '../mentor/mentor_screen.dart';
import '../progress/progress_repository.dart';
import '../ui/layout.dart';
import '../ui/links.dart';
import '../ui/theme.dart';
import 'quest_flow.dart';
import 'result_page.dart';

/// The takeaway, its limits, and what a curious person asks next.
class WhyPage extends ConsumerWidget {
  const WhyPage({
    required this.lesson,
    required this.answer,
    required this.next,
    required this.onNext,
    this.other,
    this.onOther,
    super.key,
  });

  final Lesson lesson;
  final Choice answer;
  final String next;
  final VoidCallback onNext;
  final String? other;
  final VoidCallback? onOther;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quest = lesson.quest;
    final record = ref.watch(learningRecordProvider).valueOrNull;
    final due = record?.progress(quest.concept)?.due;
    final others = lesson.scene.choices.where(
      (choice) => choice != answer && choice.verdict != Verdict.fits,
    );
    return Column(
      children: [
        Expanded(
          child: ReadingList(
            children: [
              Semantics(
                header: true,
                child: Para(quest.takeaway, style: context.text.titleLarge),
              ),
              const GroupTitle('Where it stops working', top: 24),
              Para(quest.limit, top: 4),
              const GroupTitle('When another choice is better', top: 20),
              Para(quest.alternative, top: 4),
              const SizedBox(height: 24),
              const Divider(),
              for (final Explanation(:question, :answer) in quest.why) ...[
                ExplainRow(title: question, children: [Para(answer)]),
                const Divider(indent: 20, endIndent: 20),
              ],
              if (others.isNotEmpty) ...[
                ExplainRow(
                  title: others.length == 1
                      ? 'What about the other answer?'
                      : 'What about the other answers?',
                  children: [
                    for (final (index, choice) in others.indexed) ...[
                      if (index > 0) const SizedBox(height: 24),
                      Para(
                        choice.text,
                        style: context.text.bodyLarge!.copyWith(
                          color: context.colors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Outcome(choice),
                    ],
                  ],
                ),
                const Divider(),
              ],
              const GroupTitle('The idea behind it', top: 24),
              LinkRow(
                title: quest.concept.name,
                detail: quest.concept.summary,
                onTap: () => openConcept(context, quest.concept),
              ),
              if (record != null && due != null)
                Para(
                  'Comes back ${due.seenFrom(record.today)}, in another story.',
                  style: context.text.bodySmall,
                  top: 4,
                ),
              const GroupTitle('Go further'),
              LinkRow(
                title: 'Ask about this',
                leading: Icons.chat_bubble_outline,
                onTap: () => openMentor(
                  context,
                  lesson,
                  answer.id == dontKnow.id ? null : answer,
                ),
              ),
              for (final source in quest.sources)
                LinkRow(
                  title: source.title,
                  detail: Uri.parse(source.url).host,
                  leading: Icons.open_in_new,
                  onTap: () => openLink(context, source.url),
                ),
              if (quest.sources.isEmpty)
                Para(
                  'This is a worked example. It follows from the facts in the story.',
                  style: context.text.bodySmall,
                  top: 4,
                ),
            ],
          ),
        ),
        ActionBar(
          label: next,
          onPressed: onNext,
          second: other,
          onSecond: onOther,
        ),
      ],
    );
  }
}
