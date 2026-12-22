import 'package:flutter/material.dart';

/// Fades to the next page when [child] changes. Buttons sit in the same place
/// on every page, so a page that is still fading ignores taps. A double tap
/// then does not press the next one.
class PageFade extends StatelessWidget {
  const PageFade({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200),
    transitionBuilder: _fade,
    child: child,
  );

  static Widget _fade(Widget page, Animation<double> animation) =>
      AnimatedBuilder(
        animation: animation,
        builder: (_, page) => IgnorePointer(
          ignoring: !animation.isCompleted,
          child: Opacity(opacity: animation.value, child: page),
        ),
        child: page,
      );
}
