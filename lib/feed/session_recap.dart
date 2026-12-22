import 'package:flutter/material.dart';

import '../ui/palette.dart';

/// The recap's heading says this number in words.
const decisionsBeforeRecap = 3;

Future<void> showSessionRecap(BuildContext context, String feedback) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Palette.sheet,
      builder: (_) => _SessionRecap(takeaway: _shortTakeaway(feedback)),
    );

class _SessionRecap extends StatelessWidget {
  const _SessionRecap({required this.takeaway});
  final String takeaway;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.bolt_rounded, color: Palette.lime, size: 28),
          const SizedBox(height: 12),
          const Text(
            'Three decisions in',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            takeaway,
            style: TextStyle(
              color: Palette.white(.76),
              fontSize: 16,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: Palette.lime,
                foregroundColor: Colors.black,
              ),
              child: const Text('Keep scrolling'),
            ),
          ),
        ],
      ),
    ),
  );
}

String _shortTakeaway(String feedback) {
  if (feedback.length <= 130) return feedback;
  final sentenceEnd = feedback.indexOf('.', 70);
  if (sentenceEnd > 0 && sentenceEnd <= 150) {
    return feedback.substring(0, sentenceEnd + 1);
  }
  return '${feedback.substring(0, 127).trimRight()}...';
}
