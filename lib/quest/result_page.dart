import 'package:flutter/material.dart';

import '../content/quest.dart';
import '../pictures/picture_view.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';

/// What one choice leads to.
class ResultPage extends StatelessWidget {
  const ResultPage({
    required this.choice,
    required this.isOwn,
    required this.next,
    required this.onNext,
    this.best,
    this.other,
    this.onOther,
    this.onRetrySave,
    super.key,
  });

  final Choice choice;

  /// Whether the learner picked [choice].
  final bool isOwn;

  /// Shown below [choice], when there is no page of its own for it.
  final Choice? best;
  final String next;
  final VoidCallback onNext;
  final String? other;
  final VoidCallback? onOther;

  /// Set when the answer could not be saved.
  final VoidCallback? onRetrySave;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ReadingList(
          children: [
            if (onRetrySave != null) _SaveFailed(onRetry: onRetrySave!),
            Outcome(
              choice,
              intro: isOwn ? 'You chose' : 'What works',
              isHeading: true,
            ),
            if (best case final best?) ...[
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 24),
              Outcome(best, intro: 'What works'),
            ],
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

/// A choice, how it ended, why, and the drawing of it.
class Outcome extends StatelessWidget {
  const Outcome(this.choice, {this.intro, this.isHeading = false, super.key});
  final Choice choice;
  final String? intro;
  final bool isHeading;

  @override
  Widget build(BuildContext context) {
    final verdict = choice.verdict;
    final color = verdict.color(context.colors);
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (intro != null) ...[
          Para(intro!, style: text.bodySmall),
          Para(choice.text, top: 2),
          const SizedBox(height: 20),
        ],
        Padding(
          padding: sideMargin,
          child: Row(
            spacing: 6,
            children: [
              Icon(
                verdict.icon,
                size: 20,
                color: color,
                applyTextScaling: true,
              ),
              Flexible(
                child: Text(
                  verdict.label,
                  style: text.bodyMedium!.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Semantics(
          header: isHeading,
          liveRegion: isHeading,
          child: Para(choice.result, style: text.titleLarge, top: 4),
        ),
        if (choice.onlyIf case final onlyIf?)
          Para(
            'Happens if $onlyIf.',
            style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
            top: 8,
          ),
        Para(choice.because, top: 8),
        if (choice.picture case final picture?) ...[
          const SizedBox(height: 20),
          PictureView(picture),
        ],
      ],
    );
  }
}

class _SaveFailed extends StatelessWidget {
  const _SaveFailed({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Your answer was not saved.',
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.fails,
            ),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
