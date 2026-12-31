import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import '../progress/progress_repository.dart';
import '../ui/cover.dart';
import '../ui/layout.dart';
import '../ui/page_fade.dart';
import '../ui/theme.dart';
import 'decision_page.dart';
import 'quest_flow.dart';
import 'result_page.dart';
import 'why_page.dart';

/// Leads through one quest or review, from the story to the takeaway.
class QuestView extends ConsumerWidget {
  const QuestView({
    required this.lesson,
    required this.onDone,
    this.doneLabel = 'Done',
    this.onStop,
    super.key,
  });

  final Lesson lesson;
  final VoidCallback onDone;
  final String doneLabel;

  /// Offered next to [onDone] when set.
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = questFlowProvider(lesson.scene.id);
    final flow = ref.watch(provider).valueOrNull;
    if (flow == null) return const SizedBox.expand();
    final notifier = ref.read(provider.notifier);
    final quest = lesson.quest;
    final previous = _previous(flow);
    final record = ref.watch(learningRecordProvider).requireValue;
    final isFirst = record.answers.isEmpty;

    void leave(VoidCallback next) {
      notifier.finish();
      next();
    }

    final page = switch (flow.stage) {
      Stage.decide => DecisionPage(
        scene: lesson.scene,
        attempt: record.timesAnswered(lesson.scene.id),
        selected: flow.selected,
        notice: flow.hasChanged
            ? 'This quest has changed since you answered it.'
            : isFirst
            ? 'Read what happened, then decide. There is no score.'
            : null,
        onSelect: notifier.select,
        onAnswer: notifier.answer,
      ),
      Stage.result => ResultPage(
        choice: flow.answer!,
        best: _bestUnless(flow.answer!, lesson.scene),
        onRetrySave: flow.isUnsaved ? notifier.save : null,
        next: 'Next: why',
        onNext: () => notifier.goTo(Stage.why),
        other: 'Try it again',
        onOther: notifier.restart,
      ),
      Stage.why => WhyPage(
        lesson: lesson,
        answer: flow.answer!,
        next: lesson.isReview ? doneLabel : 'Next: question 2',
        onNext: lesson.isReview
            ? () => leave(onDone)
            : () => notifier.goTo(Stage.twist),
        other: lesson.isReview
            ? (onStop == null ? null : 'Stop for today')
            : 'Skip',
        onOther: lesson.isReview
            ? (onStop == null ? null : () => leave(onStop!))
            : () => leave(onDone),
      ),
      Stage.twist => DecisionPage(
        scene: quest.twist,
        attempt: 0,
        notice: 'The same problem, made harder',
        selected: flow.selected,
        onSelect: notifier.select,
        onAnswer: notifier.answer,
      ),
      Stage.twistResult => ResultPage(
        choice: flow.twistAnswer!,
        best: _bestUnless(flow.twistAnswer!, quest.twist),
        next: doneLabel,
        onNext: () => leave(onDone),
        other: onStop == null ? null : 'Stop for today',
        onOther: onStop == null ? null : () => leave(onStop!),
      ),
    };

    return PopScope(
      canPop: previous == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) notifier.goTo(previous!);
      },
      child: Column(
        children: [
          _Steps(flow.stage, isReview: lesson.isReview),
          Expanded(
            child: PageFade(
              child: KeyedSubtree(
                key: ValueKey((lesson.scene.id, flow.stage)),
                child: page,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Choice? _bestUnless(Choice answer, Scene scene) =>
      answer.verdict == Verdict.fits ? null : scene.best;

  /// Where Android's back button goes, or null to leave the quest.
  static Stage? _previous(QuestFlow flow) => switch (flow.stage) {
    Stage.decide || Stage.result => null,
    Stage.why => Stage.result,
    Stage.twist || Stage.twistResult => Stage.why,
  };
}

/// How far the quest is, and what this page is for.
class _Steps extends StatelessWidget {
  const _Steps(this.stage, {required this.isReview});
  final Stage stage;
  final bool isReview;

  @override
  Widget build(BuildContext context) {
    final ink = context.cover.ink;
    final count = isReview ? Stage.why.index + 1 : Stage.values.length;
    final name = switch (stage) {
      Stage.decide => isReview ? 'Question' : 'Question 1',
      Stage.twist => 'Question 2',
      Stage.result || Stage.twistResult => 'What happens',
      Stage.why => 'Why',
    };
    final label = 'Step ${stage.index + 1} of $count: $name';
    final field = context.cover.field;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: field,
        // Hides a seam where the page starts between two pixels.
        boxShadow: [BoxShadow(color: field, offset: const Offset(0, 1))],
      ),
      child: ReadingWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
          child: Semantics(
            label: label,
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                if (!context.isShort)
                  CoverText(label, style: context.text.bodySmall),
                Row(
                  spacing: 4,
                  children: [
                    for (var step = 0; step < count; step++)
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: step <= stage.index
                                ? ink
                                : ink.withValues(alpha: .24),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
