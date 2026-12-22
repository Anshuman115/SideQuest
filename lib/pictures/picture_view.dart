import 'dart:math';

import 'package:flutter/material.dart' hide Step;

import '../content/picture.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';
import 'bars_view.dart';
import 'holders_view.dart';
import 'messages_view.dart';
import 'slots_view.dart';

const _stepTime = Duration(milliseconds: 280);

/// Above this text size, labels no longer fit a drawing and it becomes a list.
const _largestDrawnText = 1.3;

/// Draws a [Picture] across the full width, one step after another. Tapping
/// finishes the drawing at once.
class PictureView extends StatefulWidget {
  const PictureView(this.picture, {super.key});
  final Picture picture;

  @override
  State<PictureView> createState() => _PictureViewState();
}

class _PictureViewState extends State<PictureView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: _stepTime * widget.picture.lines.length,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown.value = 1;
    } else if (_shown.isDismissed) {
      _shown.forward();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picture = widget.picture;
    final lines = picture.lines;
    final isList =
        MediaQuery.textScalerOf(context).scale(10) > 10 * _largestDrawnText;
    return Semantics(
      container: true,
      label: [picture.caption, for (final line in lines) line.text].join('. '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _shown.value = 1,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: context.colors.band,
            border: Border.symmetric(
              horizontal: BorderSide(color: context.colors.line),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14) + sideMargin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(picture.caption, style: context.text.bodySmall),
              AnimatedBuilder(
                animation: _shown,
                builder: (context, _) {
                  final shown = max(1, (_shown.value * lines.length).ceil());
                  if (isList) return _PictureList(lines, shown: shown);
                  return switch (picture) {
                    Messages() => MessagesView(picture, shown: shown),
                    Slots() => SlotsView(picture, shown: shown),
                    Bars() => BarsView(picture, shown: shown),
                    Holders() => HoldersView(picture, shown: shown),
                  };
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hides a part until its turn, without moving the rest.
class Step extends StatelessWidget {
  const Step({required this.isShown, required this.child, super.key});
  final bool isShown;
  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: isShown,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: child,
  );
}

class _PictureList extends StatelessWidget {
  const _PictureList(this.lines, {required this.shown});
  final List<PictureLine> lines;
  final int shown;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final (index, line) in lines.indexed)
        Step(
          isShown: index < shown,
          child: Text(
            '${index + 1}. ${line.tone.mark(line.text)}',
            style: context.text.bodyLarge!.copyWith(
              color: line.tone.color(context.colors),
            ),
          ),
        ),
    ],
  );
}
