import 'package:flutter/material.dart' hide Step;

import '../content/picture.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';
import 'picture_view.dart';

class HoldersView extends StatelessWidget {
  const HoldersView(this.picture, {required this.shown, super.key});
  final Holders picture;
  final int shown;

  @override
  Widget build(BuildContext context) {
    final boxes = [
      for (final (index, holder) in picture.holders.indexed)
        Step(isShown: index < shown, child: _HolderBox(holder)),
    ];
    if (boxes.length.isOdd) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: boxes,
      );
    }
    return Column(
      spacing: 8,
      children: [
        for (var i = 0; i < boxes.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(child: boxes[i]),
                Expanded(child: boxes[i + 1]),
              ],
            ),
          ),
      ],
    );
  }
}

class _HolderBox extends StatelessWidget {
  const _HolderBox(this.holder);
  final Holder holder;

  @override
  Widget build(BuildContext context) {
    final color = holder.tone.color(context.colors);
    final label = context.text.labelMedium!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: holder.tone == Tone.plain ? context.colors.edge : color,
          width: holder.tone == Tone.plain ? 1 : 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            holder.tone.mark(holder.name),
            style: label.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
          for (final line in holder.holds) Text(line, style: label),
        ],
      ),
    );
  }
}
