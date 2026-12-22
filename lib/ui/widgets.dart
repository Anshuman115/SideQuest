import 'package:flutter/material.dart';

import '../content/side_quest.dart';
import 'palette.dart';

const _proseHeight = 1.42;

/// The small capitals above a block of content.
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.color = Palette.lime,
    this.size = 11,
  });

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: color,
      fontSize: size,
      letterSpacing: 1.1,
      fontWeight: FontWeight.w800,
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 34,
          height: 1.05,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.6,
        ),
      ),
      const SizedBox(height: 10),
      Text(subtitle, style: TextStyle(fontSize: 16, color: Palette.white(.62))),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color = Palette.surface,
    this.borderColor,
    this.padding = 16,
    this.radius = 16,
  });

  final Widget child;
  final Color color;
  final Color? borderColor;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: borderColor == null ? null : Border.all(color: borderColor!),
    ),
    child: child,
  );
}

/// A tappable [Panel] with an ink response.
class TapPanel extends StatelessWidget {
  const TapPanel({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Palette.surface,
    this.borderColor,
    this.padding = 16,
    this.radius = 16,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color color;
  final Color? borderColor;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(radius),
    child: Ink(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Palette.white(.08)),
      ),
      child: child,
    ),
  );
}

/// One answer in a set where only one can be chosen.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;

  /// Null once the answer is final.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: TapPanel(
        onTap: onTap,
        padding: 14,
        color: selected ? Palette.limeSelected : Palette.surface,
        borderColor: selected ? Palette.lime : Palette.white(.1),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 20,
              color: selected ? Palette.lime : Palette.white(.62),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

BoxDecoration _accentDecoration(Color accent) => BoxDecoration(
  color: Palette.surface,
  borderRadius: BorderRadius.circular(16),
  border: Border(left: BorderSide(color: accent, width: 3)),
);

/// A labelled block with a colored edge.
class AccentPanel extends StatelessWidget {
  const AccentPanel({
    super.key,
    required this.label,
    required this.accent,
    required this.child,
  });

  final String label;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: _accentDecoration(accent),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label, color: accent),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// An [AccentPanel] that starts closed.
class ExpandableAccentPanel extends StatelessWidget {
  const ExpandableAccentPanel({
    super.key,
    required this.label,
    required this.accent,
    required this.child,
  });

  final String label;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: _accentDecoration(accent),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: accent,
        collapsedIconColor: accent,
        title: SectionLabel(label, color: accent),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [child],
      ),
    ),
  );
}

class Prose extends StatelessWidget {
  const Prose(this.text, {super.key, this.size = 16});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: size,
      height: _proseHeight,
      color: Palette.white(.82),
    ),
  );
}

class Bullet extends StatelessWidget {
  const Bullet(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text('• $text'),
  );
}

class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 16,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}

/// A quest in a list of the user's own quests.
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.quest,
    required this.onTap,
    this.icon,
    this.status,
    this.borderColor,
  });

  final SideQuest quest;
  final VoidCallback onTap;
  final Widget? icon;
  final String? status;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TapPanel(
      onTap: onTap,
      radius: 18,
      borderColor: borderColor,
      child: Row(
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 13)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(quest.eyebrow, size: 10),
                const SizedBox(height: 6),
                Text(
                  quest.lead,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  quest.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Palette.white(.56)),
                ),
                if (status != null) ...[
                  const SizedBox(height: 7),
                  Text(
                    status!,
                    style: TextStyle(fontSize: 12, color: Palette.white(.52)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, size: 15),
        ],
      ),
    ),
  );
}

/// A quest offered as a next step at the end of a page.
class RelatedQuestTile extends StatelessWidget {
  const RelatedQuestTile({super.key, required this.quest, required this.onTap});
  final SideQuest quest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(
      quest.lead,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
    subtitle: Text(quest.title, maxLines: 2),
    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
    onTap: onTap,
  );
}
