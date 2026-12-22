import 'package:flutter/material.dart';

import 'theme.dart';

/// The space on both sides of everything that is not a full-width drawing.
const sideMargin = EdgeInsets.symmetric(horizontal: 20);

/// Keeps lines readable on wide screens.
class ReadingWidth extends StatelessWidget {
  const ReadingWidth({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: child,
    ),
  );
}

/// A scrolling page of [children], each with the side margin.
class ReadingList extends StatelessWidget {
  const ReadingList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ReadingWidth(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
      children: children,
    ),
  );
}

/// A word in the app bar that opens a sheet. The bar has a fixed height, so the
/// word grows only as much as the title does.
class SheetButton extends StatelessWidget {
  const SheetButton(this.label, {required this.sheet, super.key});
  final String label;
  final Widget sheet;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.34,
    child: TextButton(
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => sheet,
      ),
      child: Text(label),
    ),
  );
}

/// The main button of a page, always in reach, with an optional second one.
class ActionBar extends StatelessWidget {
  const ActionBar({
    required this.label,
    required this.onPressed,
    this.second,
    this.onSecond,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? second;
  final VoidCallback? onSecond;

  @override
  Widget build(BuildContext context) {
    final main = FilledButton(
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
    final other = second == null
        ? null
        : OutlinedButton(
            onPressed: onSecond,
            child: Text(second!, textAlign: TextAlign.center),
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.page,
        border: Border(top: BorderSide(color: context.colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: ReadingWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: other == null || context.hasLargeText
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [main, if (other != null) other],
                  )
                : Row(
                    spacing: 12,
                    children: [
                      Expanded(child: other),
                      Expanded(child: main),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Text inside the side margin, with space above it.
class Para extends StatelessWidget {
  const Para(this.text, {this.style, this.top = 0, super.key});
  final String text;
  final TextStyle? style;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: sideMargin + EdgeInsets.only(top: top),
    child: Text(text, style: style ?? context.text.bodyLarge),
  );
}

/// The name of a group of rows, announced as a heading.
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {this.top = 28, super.key});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Para(text, style: context.text.titleMedium, top: top),
  );
}

/// One row of a list that opens something.
class LinkRow extends StatelessWidget {
  const LinkRow({
    required this.title,
    required this.onTap,
    this.detail,
    this.status,
    this.leading,
    super.key,
  });

  final String title;
  final String? detail;

  /// One or two words at the end, such as "Due".
  final String? status;
  final IconData? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isStacked = context.hasLargeText;
    final small = context.text.bodySmall;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              if (leading != null) ...[
                Icon(
                  leading,
                  color: context.colors.inkSoft,
                  applyTextScaling: true,
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: context.text.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail!,
                        maxLines: isStacked ? 4 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: small,
                      ),
                    if (status != null && isStacked)
                      Text(status!, style: small),
                  ],
                ),
              ),
              if (status != null && !isStacked) ...[
                const SizedBox(width: 12),
                Text(status!, style: small),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A question that opens its answer in place.
class ExplainRow extends StatelessWidget {
  const ExplainRow({required this.title, required this.children, super.key});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    child: ExpansionTile(
      tilePadding: sideMargin,
      childrenPadding: const EdgeInsets.only(bottom: 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      minTileHeight: 56,
      iconColor: context.colors.ink,
      collapsedIconColor: context.colors.inkSoft,
      expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(duration: Duration(milliseconds: 180)),
      title: Text(
        title,
        style: context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
      ),
      children: children,
    ),
  );
}
