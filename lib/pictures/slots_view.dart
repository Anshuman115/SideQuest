import 'package:flutter/material.dart' hide Step;

import '../content/picture.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';
import 'picture_view.dart';

class SlotsView extends StatelessWidget {
  const SlotsView(this.picture, {required this.shown, super.key});
  final Slots picture;
  final int shown;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      for (final (index, row) in picture.rows.indexed)
        Step(isShown: index < shown, child: _SlotRowView(row)),
    ],
  );
}

class _SlotRowView extends StatelessWidget {
  const _SlotRowView(this.row);
  final SlotRow row;

  @override
  Widget build(BuildContext context) {
    final color = row.tone.color(context.colors);
    final label = context.text.labelMedium!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(row.label, style: label.copyWith(fontWeight: FontWeight.w600)),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (var place = 0; place < row.of; place++)
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(5)),
                  color: place < row.used ? color : null,
                  border: Border.all(
                    color: place < row.used ? color : context.colors.edge,
                  ),
                ),
              ),
          ],
        ),
        Text(row.tone.mark(row.count), style: label.copyWith(color: color)),
      ],
    );
  }
}
