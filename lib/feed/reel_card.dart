import 'package:flutter/material.dart';

import '../content/side_quest.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';

/// Only the choices scroll. Everything else has to fit the screen, so its size
/// depends on how much room there is.
class _Layout {
  _Layout(Size screen)
    : narrow = screen.width < 430,
      _tiny = screen.width < 350,
      _short = screen.height < 700;

  final bool narrow;
  final bool _tiny;
  final bool _short;

  T _pick<T>(T tiny, T short, T regular) =>
      _tiny ? tiny : (_short ? short : regular);

  bool get showLabel => !_tiny;
  bool get showFlow => !narrow && !_short;
  bool get showFlowHint => narrow && !_tiny;

  EdgeInsets get padding => _pick(
    const EdgeInsets.fromLTRB(10, 10, 10, 8),
    const EdgeInsets.fromLTRB(14, 14, 14, 12),
    const EdgeInsets.fromLTRB(20, 20, 20, 18),
  );
  double get gapBelowHeader => _pick(4, 10, 20);
  double get gapBelowLead => _pick(6, 10, 18);
  double get gapAboveChoose => _pick(4, 9, 14);
  double get gapAboveOptions => _pick(6, 9, 14);
  double get gapAboveButton => _short ? 8 : 12;

  int get leadLines => _pick(2, 3, 4);
  double get leadSize => _pick(19, 21, narrow ? 23 : 25);
  int get questionLines => _tiny ? 2 : 4;
  double get questionSize => _pick(14, 15, narrow ? 16 : 17);

  EdgeInsets get optionPadding => _short
      ? const EdgeInsets.symmetric(horizontal: 10, vertical: 7)
      : const EdgeInsets.symmetric(horizontal: 13, vertical: 11);
  double get optionSize => narrow ? (_short ? 12 : 13) : 14;
  double get buttonHeight => _short ? 40 : 48;
}

class ReelCard extends StatelessWidget {
  const ReelCard({
    super.key,
    required this.quest,
    required this.reason,
    required this.position,
    required this.selected,
    required this.revealed,
    required this.onSelect,
    required this.onReveal,
  });

  final SideQuest quest;
  final String reason;
  final String position;
  final int? selected;
  final bool revealed;
  final ValueChanged<int> onSelect;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final layout = _Layout(MediaQuery.sizeOf(context));
    return Container(
      padding: layout.padding,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${quest.topic}  ·  20 SEC  ·  $position',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.lime,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('20 sec', style: TextStyle(color: Palette.white(.55))),
            ],
          ),
          SizedBox(height: layout.gapBelowHeader),
          if (layout.showLabel) ...[
            const SectionLabel('PRESSURE POINT', size: 10),
            const SizedBox(height: 6),
          ],
          Text(
            quest.lead,
            maxLines: layout.leadLines,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: layout.leadSize,
              height: 1.08,
              fontWeight: FontWeight.w900,
              letterSpacing: -.8,
            ),
          ),
          SizedBox(height: layout.gapBelowLead),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Tag(
                quest.concepts.first.name,
                color: Colors.black.withValues(alpha: .18),
              ),
              _Tag(reason, color: Palette.lime.withValues(alpha: .12)),
            ],
          ),
          if (layout.showFlow) ...[
            const SizedBox(height: 8),
            _FlowPreview(steps: quest.architecture),
          ],
          if (layout.showFlowHint) ...[
            const SizedBox(height: 8),
            _FlowHint(stepCount: quest.architecture.length),
          ],
          SizedBox(height: layout.gapAboveChoose),
          SectionLabel('CHOOSE ONE', color: Palette.white(.44), size: 10),
          const SizedBox(height: 5),
          Text(
            quest.question,
            maxLines: layout.questionLines,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: layout.questionSize,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: layout.gapAboveOptions),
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
          SizedBox(height: layout.gapAboveButton),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: selected == null || revealed ? null : onReveal,
              style: FilledButton.styleFrom(
                backgroundColor: Palette.lime,
                foregroundColor: Colors.black,
                minimumSize: Size.fromHeight(layout.buttonHeight),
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

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.layout,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final _Layout layout;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: layout.optionPadding,
      decoration: BoxDecoration(
        color: selected
            ? Palette.lime.withValues(alpha: .18)
            : Palette.white(.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: selected ? Palette.lime : Palette.white(.1)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: layout.optionSize,
        ),
      ),
    ),
  );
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
  const _Tag(this.text, {required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        color: Palette.lime,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _FlowPreview extends StatelessWidget {
  const _FlowPreview({required this.steps});
  final List<ArchitectureStep> steps;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Row(
      children: [
        for (final (index, step) in steps.take(3).indexed) ...[
          if (index > 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 5),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Palette.teal,
              ),
            ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: Palette.teal.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Palette.teal.withValues(alpha: .25)),
              ),
              child: Text(
                step.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Palette.teal,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _FlowHint extends StatelessWidget {
  const _FlowHint({required this.stepCount});
  final int stepCount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.account_tree_outlined, size: 15, color: Palette.teal),
      const SizedBox(width: 6),
      Text(
        '$stepCount steps',
        style: const TextStyle(
          color: Palette.teal,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      const Spacer(),
      for (var step = 1; step <= stepCount; step++) ...[
        if (step > 1)
          const Icon(
            Icons.arrow_forward_rounded,
            size: 12,
            color: Palette.teal,
          ),
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Palette.teal.withValues(alpha: .16),
            border: Border.all(color: Palette.teal.withValues(alpha: .4)),
          ),
          child: Text(
            '$step',
            style: const TextStyle(
              color: Palette.teal,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ],
  );
}
