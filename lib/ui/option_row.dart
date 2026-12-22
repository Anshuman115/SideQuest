import 'package:flutter/material.dart';

import 'theme.dart';

/// One of several answers to the same question.
class OptionRow extends StatelessWidget {
  const OptionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.detail,
    super.key,
  });

  final String label;
  final String? detail;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: isSelected,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        color: isSelected ? context.colors.band : null,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? context.colors.ink : context.colors.edge,
              applyTextScaling: true,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    label,
                    style: context.text.bodyLarge!.copyWith(
                      fontWeight: isSelected
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                  ),
                  if (detail != null)
                    Text(detail!, style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
