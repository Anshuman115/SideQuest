import 'package:flutter/material.dart';

import '../content/quest.dart';
import '../pictures/picture_view.dart';
import '../ui/cover.dart';
import '../ui/cover_page.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import '../ui/tile.dart';
import '../ui/verdict_style.dart';
import 'quest_flow.dart';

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
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      children: [
        Expanded(
          child: CoverPage(
            beside: choice.id == dontKnow.id
                ? null
                : _Verdict(choice.verdict, color: context.cover.ink),
            top: [
              Semantics(
                header: true,
                liveRegion: true,
                child: CoverText(choice.result, style: text.headlineMedium),
              ),
              if (choice.onlyIf case final onlyIf?) ...[
                const SizedBox(height: 10),
                CoverText(
                  'Happens if $onlyIf.',
                  style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 10),
              CoverText(choice.because, style: text.bodyLarge),
            ],
            sheet: [
              if (onRetrySave != null) _SaveFailed(onRetry: onRetrySave!),
              Para(isOwn ? 'You chose' : 'What works', style: text.bodySmall),
              Para(
                choice.text,
                style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
                top: 2,
              ),
              if (choice.picture case final picture?) ...[
                const SizedBox(height: 16),
                PictureView(picture),
              ],
              if (best case final best?) ...[
                const SizedBox(height: 24),
                Tile(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Para('What works', style: text.bodySmall),
                        Outcome(best),
                      ],
                    ),
                  ),
                ),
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
}

/// A choice, how it ended, why, and the drawing of it.
class Outcome extends StatelessWidget {
  const Outcome(this.choice, {super.key});
  final Choice choice;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Para(choice.text, top: 2),
        const SizedBox(height: 14),
        Padding(
          padding: sideMargin,
          child: _Verdict(
            choice.verdict,
            color: choice.verdict.color(context.colors),
          ),
        ),
        Para(choice.result, style: text.titleMedium, top: 2),
        if (choice.onlyIf case final onlyIf?)
          Para(
            'Happens if $onlyIf.',
            style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
            top: 6,
          ),
        Para(choice.because, top: 6),
        if (choice.picture case final picture?) ...[
          const SizedBox(height: 16),
          PictureView(picture),
        ],
      ],
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict(this.verdict, {required this.color});
  final Verdict verdict;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Icon(verdict.icon, size: 22, color: color, applyTextScaling: true),
      Flexible(
        child: Text(
          verdict.label,
          style: context.text.bodyLarge!.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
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
