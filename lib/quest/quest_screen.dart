import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_configuration.dart';
import '../content/catalog.dart';
import '../content/side_quest.dart';
import '../feed/feed_repository.dart';
import '../learning/progress_repository.dart';
import '../learning/quest_attempt.dart';
import '../mentor/mentor_sheet.dart';
import '../saved/bookmark_repository.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'quest_reveal.dart';
import 'save_answer.dart';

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
  /// Null until the stored progress has been read.
  QuestAttempt? attempt;

  @override
  void initState() {
    super.initState();
    ref.read(progressRepositoryProvider).recordOpened(widget.quest.id);
    _load();
  }

  Future<void> _load() async {
    final quest = widget.quest;
    final attempts = await ref.read(progressRepositoryProvider).attempts([
      quest,
    ], DateTime.now());
    if (mounted) setState(() => attempt = attempts[quest.id]);
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    final attempt = this.attempt;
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
            const SizedBox(height: 6),
            Text(
              quest.state.note,
              style: TextStyle(fontSize: 13, color: Palette.white(.62)),
            ),
            const SizedBox(height: 14),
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
            if (attempt != null)
              if (quest.isQuarantined)
                _Withdrawn(quest: quest, choice: attempt.choice)
              else if (attempt.isAnswered)
                ..._afterReveal(quest, attempt)
              else
                ..._beforeReveal(quest, attempt),
          ],
        ),
      ),
    );
  }

  List<Widget> _beforeReveal(SideQuest quest, QuestAttempt attempt) => [
    const SectionLabel('WHAT DO YOU THINK?'),
    if (!attempt.counts) ...[
      const SizedBox(height: 6),
      Text(
        'This is practice. Your first answer is the one that counts.',
        style: TextStyle(color: Palette.white(.65)),
      ),
    ],
    const SizedBox(height: 12),
    for (final option in attempt.options)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ChoiceTile(
          label: option.label,
          selected: option == attempt.choice,
          onTap: () => _select(option),
        ),
      ),
    const SizedBox(height: 18),
    _PrimaryButton(
      label: 'Check my answer',
      onPressed: attempt.choice == null ? null : _reveal,
    ),
  ];

  List<Widget> _afterReveal(SideQuest quest, QuestAttempt attempt) => [
    QuestReveal(quest: quest, choice: attempt.choice!),
    const SizedBox(height: 18),
    OutlinedButton.icon(
      onPressed: () => setState(
        () => this.attempt = QuestAttempt.practice(quest, DateTime.now()),
      ),
      icon: const Icon(Icons.replay),
      label: const Text('Try it again'),
    ),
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
    final related = visibleQuests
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

  void _select(QuestOption choice) {
    setState(() => attempt = attempt!.choose(choice));
    if (!attempt!.counts) return;
    ref.read(progressRepositoryProvider).saveDraft(widget.quest.id, choice);
    // Discover opens here if the app closes before the quest is finished.
    ref.read(feedRepositoryProvider).savePosition(widget.quest.id);
  }

  void _reveal() {
    final answered = attempt!.answer();
    setState(() => attempt = answered);
    if (answered.counts) {
      saveAnswer(context, ref, widget.quest, answered.choice!);
    }
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.quest});
  final SideQuest quest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved =
        ref.watch(bookmarkedIdsProvider).valueOrNull?.contains(quest.id) ??
        false;
    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        const Spacer(),
        IconButton(
          tooltip: saved ? 'Remove from saved' : 'Save quest',
          onPressed: () =>
              ref.read(bookmarkRepositoryProvider).toggle(quest.id),
          icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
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

/// Stands in for the choices and the explanation, which may be wrong.
class _Withdrawn extends StatelessWidget {
  const _Withdrawn({required this.quest, required this.choice});
  final SideQuest quest;
  final QuestOption? choice;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AccentPanel(
        label: 'WHAT WAS WRONG',
        accent: Palette.pink,
        child: Prose(quest.problem!),
      ),
      if (choice != null) ...[
        const SizedBox(height: 14),
        AccentPanel(
          label: 'YOUR ANSWER',
          accent: Palette.sky,
          child: Prose(choice!.label),
        ),
      ],
    ],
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

