import 'dart:math';

import 'package:flutter/material.dart' hide Step;

import '../content/picture.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';
import 'picture_view.dart';

class BarsView extends StatelessWidget {
  const BarsView(this.picture, {required this.shown, super.key});
  final Bars picture;
  final int shown;

  @override
  Widget build(BuildContext context) {
    final limit = picture.limit;
    final longest = [
      for (final bar in picture.bars) bar.end,
      if (limit != null) limit.at,
    ].reduce(max);
    final label = context.text.labelMedium!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final (index, bar) in picture.bars.indexed)
          Step(
            isShown: index < shown,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(child: Text(bar.label, style: label)),
                    Text(
                      bar.tone.mark(picture.amount(bar)),
                      style: label.copyWith(
                        color: bar.tone.color(context.colors),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                CustomPaint(
                  size: const Size.fromHeight(16),
                  painter: _BarPainter(
                    start: bar.start / longest,
                    end: bar.end / longest,
                    limit: limit == null ? null : limit.at / longest,
                    color: bar.tone.color(context.colors),
                    colors: context.colors,
                  ),
                ),
              ],
            ),
          ),
        if (limit != null)
          Row(
            spacing: 8,
            children: [
              SizedBox(
                width: 3,
                height: 14,
                child: ColoredBox(color: context.colors.costs),
              ),
              Expanded(
                child: Text(
                  '${limit.label}: ${picture.withUnit(Bars.number(limit.at))}',
                  style: label,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.start,
    required this.end,
    required this.limit,
    required this.color,
    required this.colors,
  });

  /// Shares of the full width.
  final double start;
  final double end;
  final double? limit;
  final Color color;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    const round = Radius.circular(5);
    final width = size.width - 2;
    final left = start * width;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(0, 2, size.width, size.height - 2, round),
        Paint()..color = colors.line,
      )
      ..drawRRect(
        // Even the shortest bar stays visible.
        RRect.fromLTRBR(
          left,
          2,
          max(left + 4, end * width),
          size.height - 2,
          round,
        ),
        Paint()..color = color,
      );
    if (limit case final limit?) {
      canvas.drawRect(
        Rect.fromLTWH(limit * width - 1, 0, 3, size.height),
        Paint()..color = colors.costs,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      start != old.start ||
      end != old.end ||
      limit != old.limit ||
      color != old.color;
}
