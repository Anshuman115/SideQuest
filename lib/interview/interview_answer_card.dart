import 'package:flutter/material.dart';

import '../ai/ai_provider.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'interview_review.dart';
import 'interview_steps.dart';

class InterviewAnswerCard extends StatelessWidget {
  const InterviewAnswerCard({
    super.key,
    required this.step,
    required this.answer,
    required this.review,
    required this.reviewing,
    required this.reviewError,
    required this.provider,
    required this.onReview,
  });

  final InterviewStep step;
  final String answer;
  final InterviewReview? review;
  final bool reviewing;
  final String? reviewError;
  final AiProvider provider;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(
            step.label.toUpperCase(),
            color: Palette.white(.5),
            size: 10,
          ),
          const SizedBox(height: 6),
          Text(answer, style: const TextStyle(height: 1.35)),
          const SizedBox(height: 12),
          if (reviewing)
            const Row(
              children: [
                ButtonSpinner(),
                SizedBox(width: 10),
                Text('AI is reviewing this answer...'),
              ],
            )
          else if (review case final review?)
            _Review(review: review, onReviewAgain: onReview)
          else
            _Unreviewed(
              message: reviewError ?? 'This answer has not been reviewed yet.',
              provider: provider,
              onReview: onReview,
            ),
          const SizedBox(height: 8),
          Material(
            color: Colors.transparent,
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              dense: true,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: const Text(
                'Manual self-check',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              children: step.checkpoints.map(Bullet.new).toList(),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Unreviewed extends StatelessWidget {
  const _Unreviewed({
    required this.message,
    required this.provider,
    required this.onReview,
  });
  final String message;
  final AiProvider provider;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Panel(
      padding: 12,
      radius: 12,
      color: Palette.pink.withValues(alpha: .08),
      borderColor: Palette.pink.withValues(alpha: .25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('UNREVIEWED', color: Palette.pink, size: 10),
          const SizedBox(height: 5),
          Text(message),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onReview,
            child: Text('Review with ${provider.label}'),
          ),
        ],
      ),
    ),
  );
}

class _Review extends StatelessWidget {
  const _Review({required this.review, required this.onReviewAgain});
  final InterviewReview review;
  final VoidCallback onReviewAgain;

  @override
  Widget build(BuildContext context) {
    final color = switch (review.rating) {
      >= 4 => Palette.lime,
      3 => Palette.amber,
      _ => Palette.pink,
    };
    return Panel(
      padding: 14,
      radius: 14,
      color: color.withValues(alpha: .08),
      borderColor: color.withValues(alpha: .3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${review.readinessLabel}  ${review.rating}/5',
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                review.provider.label,
                style: TextStyle(color: Palette.white(.5), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.summary, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 12),
          ..._list('WHAT WORKED', review.strengths, Palette.lime),
          ..._list('MISSING OR TOO SHALLOW', review.gaps, Palette.amber),
          if (review.incorrectAssumptions.isNotEmpty)
            ..._list(
              'INCORRECT ASSUMPTIONS',
              review.incorrectAssumptions,
              Palette.pink,
            ),
          const SizedBox(height: 6),
          const SectionLabel(
            'INTERVIEWER FOLLOW-UP',
            color: Palette.sky,
            size: 10,
          ),
          const SizedBox(height: 5),
          Text(review.followUp),
          const SizedBox(height: 7),
          Text(
            'Model: ${review.model}',
            style: TextStyle(fontSize: 10, color: Palette.white(.62)),
          ),
          TextButton(
            onPressed: onReviewAgain,
            child: const Text('Review again'),
          ),
        ],
      ),
    );
  }

  List<Widget> _list(String label, List<String> values, Color color) => [
    SectionLabel(label, color: color, size: 10),
    const SizedBox(height: 4),
    ...values.map(Bullet.new),
    const SizedBox(height: 6),
  ];
}
