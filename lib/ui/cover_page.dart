import 'package:flutter/material.dart';

import '../content/quest.dart';
import 'cover.dart';
import 'cover_art.dart';
import 'layout.dart';
import 'theme.dart';

/// A page that starts on the color of its topic and goes on in a raised sheet.
class CoverPage extends StatelessWidget {
  const CoverPage({
    this.beside,
    required this.top,
    required this.sheet,
    super.key,
  });

  /// Next to the shapes, where there is little room.
  final Widget? beside;
  final List<Widget> top;
  final List<Widget> sheet;

  @override
  Widget build(BuildContext context) {
    final words = [
      for (final item in top) Padding(padding: sideMargin, child: item),
    ];
    return SingleChildScrollView(
      child: ColoredBox(
        color: context.cover.field,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReadingWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (context.hasLargeText || !context.isWide) ...[
                    _Head(beside: beside),
                    ...words,
                  ] else
                    _WideHead(beside: beside, words: words),
                  const SizedBox(height: 18),
                ],
              ),
            ),
            Material(
              color: context.colors.sheet,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: ReadingWidth(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: 20,
                    bottom: 28 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: sheet,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.beside});
  final Widget? beside;

  @override
  Widget build(BuildContext context) {
    if (context.hasLargeText) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: beside,
      );
    }
    // Small phones keep more of their height for the text.
    final artSize = (MediaQuery.sizeOf(context).height * .11).clamp(
      72.0,
      112.0,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 12),
              child: beside,
            ),
          ),
          // The shapes run off the edge of the page.
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: .9,
              child: CoverArt(context.cover, size: artSize),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideHead extends StatelessWidget {
  const _WideHead({required this.beside, required this.words});
  final Widget? beside;
  final List<Widget> words;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (beside != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: beside,
              ),
            ...words,
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 20),
        child: CoverArt(context.cover, size: 104),
      ),
    ],
  );
}

/// A block in the color of its topic, with its shapes in the top corner.
class CoverCard extends StatelessWidget {
  const CoverCard({
    required this.domain,
    this.beside,
    this.below = const [],
    this.artSize = 84,
    this.onTap,
    super.key,
  });

  final Domain domain;
  final Widget? beside;
  final List<Widget> below;
  final double artSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CoverTheme(
    domain: domain,
    child: Builder(
      builder: (context) => Material(
        color: context.cover.field,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: beside ?? const SizedBox.shrink()),
                    if (!context.hasLargeText || beside == null)
                      CoverArt(context.cover, size: artSize),
                  ],
                ),
                if (below.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, right: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: below,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
