import 'package:flutter/material.dart';

import 'theme.dart';

/// A raised block that can be tapped.
class Tile extends StatelessWidget {
  const Tile({required this.child, this.onTap, this.color, super.key});
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;

  static const _corners = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _corners,
        boxShadow: context.colors.shadow,
      ),
      child: Material(
        color: color ?? context.colors.card,
        borderRadius: _corners,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    ),
  );
}
