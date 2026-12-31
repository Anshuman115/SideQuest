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
    final previous = flow.stage == Stage.decide
        ? null
        : Stage.values[flow.stage.index - 1];
    final record = ref.watch(learningRecordProvider).requireValue;
    final isFirst = record.answers.isEmpty;
    // The answer given just now must not change the order of its own choices.
    final isCounted = flow.answer != null && !flow.isUnsaved;

    void leave(VoidCallback next) {
      notifier.finish();
      next();
    }

    final page = switch (flow.stage) {
      Stage.decide => DecisionPage(
        scene: lesson.scene,
        attempt: record.timesAnswered(lesson.scene.id) - (isCounted ? 1 : 0),
        selected: flow.selected,
        answered: flow.answer,
        notice: flow.answer != null
            ? null
            : flow.hasChanged
            ? 'This quest has changed since you answered it.'
            : isFirst
            ? 'Read what happened, then decide. There is no score.'
            : null,
        onSelect: notifier.select,
        onAnswer: notifier.answer,
        onNext: () => notifier.goTo(Stage.result),
        onRestart: notifier.restart,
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
        answered: flow.twistAnswer,
        onSelect: notifier.select,
        onAnswer: notifier.answer,
        onNext: () => notifier.goTo(Stage.twistResult),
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
        if (!didPop && previous != null) notifier.goTo(previous);
      },
      child: Column(
        children: [
          _Steps(
            flow,
            isReview: lesson.isReview,
            previous: previous,
            onOpen: notifier.goTo,
          ),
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
}

/// How far the quest is, what this page is for, and the way to other steps.
class _Steps extends StatelessWidget {
  const _Steps(
    this.flow, {
    required this.isReview,
    required this.previous,
    required this.onOpen,
  });

  final QuestFlow flow;
  final bool isReview;
  final Stage? previous;
  final ValueChanged<Stage> onOpen;

  String _name(Stage stage) => switch (stage) {
    Stage.decide => isReview ? 'Question' : 'Question 1',
    Stage.twist => 'Question 2',
    Stage.result || Stage.twistResult => 'What happens',
    Stage.why => 'Why',
  };

  @override
  Widget build(BuildContext context) {
    final ink = context.cover.ink;
    final stage = flow.stage;
    final steps = isReview
        ? Stage.values.sublist(0, Stage.why.index + 1)
        : Stage.values;
    final field = context.cover.field;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: field,
        // Hides a seam where the page starts between two pixels.
        boxShadow: [BoxShadow(color: field, offset: const Offset(0, 1))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ReadingWidth(
          child: Padding(
            padding: EdgeInsets.only(
              left: previous == null ? 20 : 4,
              right: 20,
            ),
            child: Row(
              children: [
                if (previous case final previous?)
                  IconButton(
                    tooltip: 'Previous step',
                    color: ink,
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => onOpen(previous),
                  ),
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            CoverText(
                              'Step ${stage.index + 1} of ${steps.length}: '
                              '${_name(stage)}',
                              style: context.text.bodySmall,
                            ),
                            Row(
                              spacing: 4,
                              children: [
                                for (final step in steps)
                                  Expanded(
                                    child: Container(
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: step.index <= stage.index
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
                      // Each bar opens its step. The whole height can be tapped.
                      Positioned.fill(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final step in steps)
                              Expanded(
                                child: step != stage && flow.canOpen(step)
                                    ? Semantics(
                                        button: true,
                                        label:
                                            'Go to step ${step.index + 1}: '
                                            '${_name(step)}',
                                        child: InkWell(
                                          onTap: () => onOpen(step),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
