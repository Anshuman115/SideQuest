import 'package:flutter/material.dart';

import '../content/quest.dart';
import 'cover_art.dart';
import 'theme.dart';
import 'tile.dart';

/// The space on both sides of everything that is not a full-width drawing.
const sideMargin = EdgeInsets.symmetric(horizontal: 20);

/// Keeps lines readable on wide screens.
class ReadingWidth extends StatelessWidget {
  const ReadingWidth({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    bottom: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: child,
      ),
    ),
  );
}

/// A page with something to type. When the keyboard leaves little room, only
/// the text stays.
class WritingPage extends StatelessWidget {
  const WritingPage({
    required this.appBar,
    required this.body,
    this.bottom,
    super.key,
  });

  final AppBar appBar;
  final Widget body;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      final isTight = constraints.maxHeight - keyboard < 240;
      return Scaffold(
        appBar: isTight ? null : appBar,
        body: SafeArea(
          left: false,
          right: false,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: body),
              if (!isTight && bottom != null) bottom!,
            ],
          ),
        ),
      );
    },
  );
}

/// A scrolling page of [children], each with the side margin.
class ReadingList extends StatelessWidget {
  const ReadingList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ReadingWidth(
    child: ListView(
      padding: EdgeInsets.only(
        top: 8,
        bottom: 32 + MediaQuery.paddingOf(context).bottom,
      ),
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
      style: TextButton.styleFrom(
        foregroundColor: AppBarTheme.of(context).foregroundColor,
      ),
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
        color: context.colors.bar,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ReadingWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: other == null || (context.hasLargeText && !context.isWide)
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [main, if (other != null) other],
                  )
                : Row(
                    spacing: 10,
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

/// One row of a list that opens something. With a [domain] it starts with the
/// shapes of that topic, and without one it is a raised block.
class LinkRow extends StatelessWidget {
  const LinkRow({
    required this.title,
    required this.onTap,
    this.detail,
    this.status,
    this.domain,
    this.leading,
    this.trailing = Icons.chevron_right,
    super.key,
  });

  final String title;
  final String? detail;

  /// One or two words at the end, such as "Due".
  final String? status;
  final Domain? domain;
  final IconData? leading;
  final IconData trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isStacked = context.hasLargeText;
    final small = context.text.bodySmall;
    final soft = context.colors.inkSoft;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        spacing: 14,
        children: [
          if (domain case final domain?) TopicThumb(domain),
          if (leading != null) Icon(leading, applyTextScaling: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: context.text.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    maxLines: isStacked ? 4 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: small,
                  ),
                if (status != null && isStacked) Text(status!, style: small),
              ],
            ),
          ),
          if (status != null && !isStacked) Text(status!, style: small),
          if (domain == null && onTap != null) Icon(trailing, color: soft),
        ],
      ),
    );
    return Semantics(
      button: true,
      child: domain == null
          ? Tile(onTap: onTap, child: row)
          : InkWell(onTap: onTap, child: row),
    );
  }
}

/// A question that opens its answer in place.
class ExplainRow extends StatelessWidget {
  const ExplainRow({required this.title, required this.children, super.key});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Tile(
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.only(left: 20, right: 16),
        childrenPadding: const EdgeInsets.only(bottom: 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        minTileHeight: 60,
        iconColor: context.colors.ink,
        collapsedIconColor: context.colors.inkSoft,
        expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
            ? AnimationStyle.noAnimation
            : const AnimationStyle(duration: Duration(milliseconds: 180)),
        title: Text(
          title,
          style: context.text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
        ),
        children: children,
      ),
    ),
  );
}
