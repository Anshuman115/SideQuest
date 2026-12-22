import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import '../progress/progress_repository.dart';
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
        isOwn: true,
        onRetrySave: flow.isUnsaved ? notifier.save : null,
        next: flow.answer!.verdict == Verdict.fits
            ? 'Why this fits'
            : 'See what works',
        onNext: () => notifier.goTo(
          flow.answer!.verdict == Verdict.fits ? Stage.why : Stage.best,
        ),
        other: 'Try it again',
        onOther: notifier.restart,
      ),
      Stage.best => ResultPage(
        choice: lesson.scene.best,
        isOwn: false,
        next: 'Why this fits',
        onNext: () => notifier.goTo(Stage.why),
      ),
      Stage.why => WhyPage(
        lesson: lesson,
        answer: flow.answer!,
        next: lesson.isReview ? doneLabel : 'Make it harder',
        onNext: lesson.isReview
            ? () => leave(onDone)
            : () => notifier.goTo(Stage.twist),
        other: lesson.isReview
            ? (onStop == null ? null : 'Stop here')
            : 'Skip it',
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
        best: flow.twistAnswer!.verdict == Verdict.fits
            ? null
            : quest.twist.best,
        isOwn: true,
        next: doneLabel,
        onNext: () => leave(onDone),
        other: onStop == null ? null : 'Stop here',
        onOther: onStop == null ? null : () => leave(onStop!),
      ),
    };

    return PopScope(
      canPop: previous == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) notifier.goTo(previous!);
      },
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        transitionBuilder: _fade,
        child: KeyedSubtree(
          key: ValueKey((lesson.scene.id, flow.stage)),
          child: page,
        ),
      ),
    );
  }

  /// Buttons sit in the same place on every page. A page that is still fading
  /// ignores taps, so a double tap does not press the next one.
  static Widget _fade(Widget page, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        builder: (_, page) => IgnorePointer(
          ignoring: !animation.isCompleted,
          child: Opacity(opacity: animation.value, child: page),
        ),
        child: page,
      );

  /// Where Android's back button goes, or null to leave the quest.
  static Stage? _previous(QuestFlow flow) => switch (flow.stage) {
    Stage.decide || Stage.result => null,
    Stage.best => Stage.result,
    Stage.why =>
      flow.answer!.verdict == Verdict.fits ? Stage.result : Stage.best,
    Stage.twist || Stage.twistResult => Stage.why,
  };
}
