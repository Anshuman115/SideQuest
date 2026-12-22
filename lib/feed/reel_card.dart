import 'package:flutter/material.dart';

import '../content/side_quest.dart';
import '../learning/quest_attempt.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';

class ReelCard extends StatelessWidget {
  const ReelCard({
    super.key,
    required this.quest,
    required this.reason,
    required this.position,
    required this.attempt,
    required this.onSelect,
    required this.onReveal,
  });

  final SideQuest quest;
  final String reason;
  final String position;
  final QuestAttempt attempt;
  final ValueChanged<QuestOption> onSelect;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final QuestAttempt(:choice, isAnswered: revealed) = attempt;
    final small = MediaQuery.sizeOf(context).width < 430;
    return Container(
      padding: EdgeInsets.all(small ? 14 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Palette.limeGlow, Palette.sheet],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Palette.lime.withValues(alpha: .26)),
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 7,
                children: [
                  for (final (index, option) in quest.options.indexed)
                    _Option(
                      label: option.label,
                      selected: selected == index,
                      onTap: revealed ? null : () => onSelect(index),
                      layout: layout,
                    ),
                  if (revealed) _Feedback(option: quest.options[selected!]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: choice == null || revealed ? null : onReveal,
              style: FilledButton.styleFrom(
                backgroundColor: Palette.lime,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(
                revealed ? 'Swipe for the next one' : 'Reveal the trade-off',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feedback extends StatefulWidget {
  const _Feedback({required this.option});
  final QuestOption option;

  @override
  State<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends State<_Feedback> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.of(context).position.ensureVisible(
        context.findRenderObject()!,
        duration: const Duration(milliseconds: 160),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.option.isCorrect ? 'Good call.' : 'Not yet.',
          style: const TextStyle(
            color: Palette.lime,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.option.feedback,
          style: TextStyle(color: Palette.white(.75), height: 1.25),
        ),
      ],
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: Palette.lime,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
