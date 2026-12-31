import 'package:flutter/material.dart';

import 'theme.dart';
import 'tile.dart';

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

  /// Null when the choice is made and can only be read.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.colors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: Tile(
        color: isSelected ? scheme.primary : null,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: isSelected ? scheme.onPrimary : colors.edge,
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
                        color: isSelected ? scheme.onPrimary : null,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: context.text.bodySmall!.copyWith(
                          color: isSelected ? scheme.onPrimary : null,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
