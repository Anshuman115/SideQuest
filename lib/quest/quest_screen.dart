import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_configuration.dart';
import '../content/catalog.dart';
import '../content/side_quest.dart';
import '../learning/progress_repository.dart';
import '../mentor/mentor_sheet.dart';
import '../saved/bookmark_repository.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'quest_reveal.dart';

class QuestScreen extends ConsumerStatefulWidget {
  const QuestScreen({super.key, required this.quest});
  final SideQuest quest;

  static Future<void> open(BuildContext context, SideQuest quest) =>
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => QuestScreen(quest: quest)));

  @override
  ConsumerState<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends ConsumerState<QuestScreen> {
  QuestOption? selected;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    ref.read(progressRepositoryProvider).recordOpened(widget.quest.id);
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          cacheExtent: 1200,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            _TopBar(quest: quest),
            const SizedBox(height: 25),
            SectionLabel(
              quest.eyebrow,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const SectionLabel('THE INCIDENT', size: 10),
            const SizedBox(height: 8),
            Text(
              quest.hook,
              style: const TextStyle(
                fontSize: 25,
                height: 1.18,
                fontWeight: FontWeight.w900,
                letterSpacing: -.7,
              ),
            ),
            const SizedBox(height: 18),
            _Prompt(
              label: 'INTERVIEW PROMPT',
              text: quest.title,
              size: 17,
              color: Palette.limeSurface,
              borderColor: Palette.lime.withValues(alpha: .18),
            ),
            const SizedBox(height: 18),
            _Prompt(
              label: 'DESIGN QUESTION',
              text: quest.question,
              size: 18,
              color: Palette.surface,
              borderColor: Palette.white(.09),
            ),
            const SizedBox(height: 26),
            _HldFrame(quest: quest),
            const SizedBox(height: 18),
            if (revealed) ..._afterReveal(quest) else ..._beforeReveal(quest),
          ],
        ),
      ),
    );
  }

  List<Widget> _beforeReveal(SideQuest quest) => [
    const SectionLabel('WHAT DO YOU THINK?'),
    const SizedBox(height: 12),
    for (final option in quest.options)
      _Choice(
        label: option.label,
        selected: option == selected,
        onTap: () => setState(() => selected = option),
      ),
    const SizedBox(height: 18),
    _PrimaryButton(
      label: 'Check my answer',
      onPressed: selected == null ? null : _reveal,
    ),
  ];

  List<Widget> _afterReveal(SideQuest quest) => [
    QuestReveal(quest: quest, choice: selected!),
    const SizedBox(height: 24),
    ..._related(quest),
    const SizedBox(height: 14),
    OutlinedButton.icon(
      onPressed: () => showMentorSheet(context, quest),
      icon: const Icon(Icons.auto_awesome),
      label: Text(
        'Ask ${ref.watch(aiConfigurationProvider).provider.label} about this',
      ),
    ),
    const SizedBox(height: 12),
    _PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
  ];

  List<Widget> _related(SideQuest quest) {
    final related = quests
        .where(
          (other) =>
              other != quest && other.concepts.any(quest.concepts.contains),
        )
        .take(3);
    return [
      if (related.isNotEmpty) const SectionLabel('RELATED QUESTIONS'),
      for (final other in related)
        RelatedQuestTile(
          quest: other,
          onTap: () => QuestScreen.open(context, other),
        ),
    ];
  }

  void _reveal() {
    setState(() => revealed = true);
    ref.read(progressRepositoryProvider).recordAnswer(widget.quest, selected!);
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.quest});
  final SideQuest quest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(bookmarkedIdsProvider).valueOrNull ?? const {};
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        const Spacer(),
        IconButton(
          onPressed: () =>
              ref.read(bookmarkRepositoryProvider).toggle(quest.id),
          icon: Icon(
            saved.contains(quest.id) ? Icons.bookmark : Icons.bookmark_outline,
          ),
        ),
        const SizedBox(width: 4),
        Text(quest.estimate, style: TextStyle(color: Palette.white(.55))),
      ],
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.label,
    required this.text,
    required this.size,
    required this.color,
    required this.borderColor,
  });
  final String label;
  final String text;
  final double size;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Panel(
    color: color,
    borderColor: borderColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label, size: 10),
        const SizedBox(height: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: size,
            height: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TapPanel(
      onTap: onTap,
      color: selected ? Palette.limeSelected : Palette.surface,
      borderColor: selected ? Palette.lime : Palette.white(.1),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          if (selected) const Icon(Icons.check_circle, color: Palette.lime),
        ],
      ),
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 17),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Colors.black,
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
  );
}

class _HldFrame extends StatelessWidget {
  const _HldFrame({required this.quest});
  final SideQuest quest;

  @override
  Widget build(BuildContext context) {
    final tools = quest.referenceTools;
    return Panel(
      color: Palette.sunken,
      borderColor: Palette.white(.08),
      padding: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(
            'HLD INTERVIEW FRAME',
            color: Palette.teal,
            size: 10,
          ),
          const SizedBox(height: 7),
          Text(
            'Start with RPS and storage estimates. Name the API and data model. Pick consistency and partitioning. Design retries, backpressure, observability, and the trade-off.',
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: Palette.white(.68),
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final name in [
                'Requirements',
                'Capacity planning',
                'API contract',
                'Failure modes',
                for (final concept in quest.concepts) concept.name,
              ])
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.teal.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Palette.paleTeal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (tools.isNotEmpty) ...[
            const SizedBox(height: 12),
            const SectionLabel(
              'REFERENCE TOOLS',
              color: Palette.amber,
              size: 10,
            ),
            const SizedBox(height: 6),
            Text(
              tools.join('  ·  '),
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                color: Palette.white(.62),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
