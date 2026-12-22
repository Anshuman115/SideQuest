import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../data/local/database.dart';
import '../../data/hld_tool_catalog.dart';
import '../../data/quest_editorial.dart';
import '../../data/source_catalog.dart';
import '../../domain/ai_models.dart';
import '../../domain/models.dart';
import '../../services/ai_provider_client.dart';
import '../brain/concept_detail_screen.dart';
import 'architecture_diagram.dart';
import 'quest_architecture_catalog.dart';

class QuestScreen extends ConsumerStatefulWidget {
  const QuestScreen({super.key, required this.quest});
  final SideQuest quest;

  @override
  ConsumerState<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends ConsumerState<QuestScreen> {
  int? selected;
  bool revealed = false;
  bool recorded = false;

  @override
  void initState() {
    super.initState();
    ref.read(progressRepositoryProvider).recordSeen(widget.quest.id);
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    final saved = (ref.watch(bookmarkedIdsProvider).valueOrNull ?? const {})
        .contains(quest.id);
    final rabbitHoles =
        (ref.watch(sideQuestsProvider).valueOrNull ?? const <SideQuest>[])
            .where(
              (candidate) =>
                  candidate.id != quest.id &&
                  candidate.concepts.any(quest.concepts.contains),
            )
            .take(3)
            .toList();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          cacheExtent: 1200,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () =>
                      ref.read(bookmarkRepositoryProvider).toggle(quest.id),
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
                ),
                const SizedBox(width: 4),
                Text(
                  quest.estimate,
                  style: TextStyle(color: Colors.white.withValues(alpha: .55)),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Text(
              quest.eyebrow,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'THE INCIDENT',
              style: TextStyle(
                color: Color(0xFFC6F66A),
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              questStory(quest),
              style: const TextStyle(
                fontSize: 25,
                height: 1.18,
                fontWeight: FontWeight.w900,
                letterSpacing: -.7,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1D281B),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFC6F66A).withValues(alpha: .18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'INTERVIEW PROMPT',
                    style: TextStyle(
                      color: Color(0xFFC6F66A),
                      fontSize: 10,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    quest.title,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF191E1A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: .09)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DESIGN QUESTION',
                    style: TextStyle(
                      color: Color(0xFFC6F66A),
                      fontSize: 10,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    quest.question,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            _HldFrame(quest: quest),
            const SizedBox(height: 18),
            if (!revealed) ...[
              _Guess(
                options: quest.options,
                selected: selected,
                onSelect: (value) => setState(() => selected = value),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: selected == null ? null : _commitGuess,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.black,
                ),
                child: const Text(
                  'Check my answer',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
            if (revealed) ...[
              _Reveal(quest: quest, selectedOption: quest.options[selected!]),
              if (rabbitHoles.isNotEmpty) _RabbitHoles(quests: rabbitHoles),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => _openMentor(context),
                icon: const Icon(Icons.auto_awesome),
                label: Text(
                  'Ask ${ref.watch(aiConfigurationProvider).provider.label} '
                  'about this',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.black,
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _commitGuess() async {
    if (selected == null || recorded) return;
    setState(() => recorded = true);
    await ref
        .read(progressRepositoryProvider)
        .recordCompletion(
          quest: widget.quest,
          selectedOption: widget.quest.options[selected!],
        );
    if (!mounted) return;
    setState(() => revealed = true);
  }

  void _openMentor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF191E1A),
      builder: (_) => _MentorSheet(quest: widget.quest),
    );
  }
}

class _RabbitHoles extends StatelessWidget {
  const _RabbitHoles({required this.quests});
  final List<SideQuest> quests;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RELATED QUESTIONS',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: Color(0xFFC6F66A),
          ),
        ),
        const SizedBox(height: 8),
        ...quests.map(
          (quest) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              questLead(quest),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(quest.title, maxLines: 2),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => QuestScreen(quest: quest)),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Guess extends StatelessWidget {
  const _Guess({
    required this.options,
    required this.selected,
    required this.onSelect,
  });
  final List<QuestOption> options;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'WHAT DO YOU THINK?',
        style: TextStyle(
          letterSpacing: 1.2,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Color(0xFFC6F66A),
        ),
      ),
      const SizedBox(height: 12),
      ...List.generate(
        options.length,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () => onSelect(index),
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected == index
                    ? const Color(0xFF26341F)
                    : const Color(0xFF191E1A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected == index
                      ? const Color(0xFFC6F66A)
                      : Colors.white.withValues(alpha: .1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      options[index].label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected == index)
                    const Icon(Icons.check_circle, color: Color(0xFFC6F66A)),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _HldFrame extends ConsumerWidget {
  const _HldFrame({required this.quest});
  final SideQuest quest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allConcepts = ref.watch(conceptsProvider).valueOrNull ?? const [];
    final concepts = <String>[
      'Requirements',
      'Capacity planning',
      'API contract',
      'Failure modes',
      ...quest.concepts
          .map(
            (id) => allConcepts
                .where((concept) => concept.id == id)
                .map((concept) => concept.name)
                .firstWhere((value) => true, orElse: () => ''),
          )
          .where((value) => value.isNotEmpty),
    ];
    final tools = hldToolsFor(quest.concepts);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF151A16),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'HLD INTERVIEW FRAME',
            style: TextStyle(
              color: Color(0xFF69E3C5),
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Start with RPS and storage estimates. Name the API and data model. Pick consistency and partitioning. Design retries, backpressure, observability, and the trade-off.',
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: Colors.white.withValues(alpha: .68),
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: concepts
                .map(
                  (name) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF69E3C5).withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9DEBD7),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          if (tools.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'REFERENCE TOOLS',
              style: TextStyle(
                color: Color(0xFFFFBF69),
                fontSize: 10,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tools.join('  ·  '),
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                color: Colors.white.withValues(alpha: .62),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Reveal extends ConsumerWidget {
  const _Reveal({required this.quest, required this.selectedOption});
  final SideQuest quest;
  final QuestOption selectedOption;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = switch (quest.status) {
      VerificationStatus.publiclyDocumented => 'SOURCE-BACKED',
      VerificationStatus.engineeringInference => 'ENGINEERING REASONING',
      VerificationStatus.hypothetical => 'TEACHING EXAMPLE',
    };
    final concepts = ref.watch(conceptsProvider).valueOrNull ?? const [];
    final architecture = questArchitectures[quest.id];
    final referenceTools = hldToolsFor(quest.concepts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GuessResult(option: selectedOption),
        _Section(
          label: 'SHORT ANSWER',
          text: quest.answer,
          accent: const Color(0xFFC6F66A),
        ),
        _Section(
          label: 'SIMPLE VERSION',
          text: quest.eli5,
          accent: const Color(0xFF9DD8FF),
        ),
        _ExpandableSection(
          label: 'HOW IT WORKS',
          text: quest.engineering,
          accent: const Color(0xFFFFBF69),
        ),
        if (referenceTools.isNotEmpty)
          _ExpandableSection(
            label: 'REFERENCE IMPLEMENTATIONS',
            text:
                '${referenceTools.join(' · ')}. Compare their latency, consistency, failure behaviour, and operating cost before choosing one.',
            accent: const Color(0xFFFFBF69),
          ),
        if (architecture != null) ArchitectureDiagram(steps: architecture),
        const SizedBox(height: 22),
        const Text(
          'HLD KEYWORDS',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
            color: Color(0xFFC6F66A),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: quest.concepts.map((id) {
            final matches = concepts.where((value) => value.id == id);
            if (matches.isEmpty) return const SizedBox.shrink();
            final concept = matches.first;
            return ActionChip(
              label: Text(concept.name),
              tooltip: concept.definition,
              side: BorderSide(
                color: Color(concept.color).withValues(alpha: .5),
              ),
              backgroundColor: Color(concept.color).withValues(alpha: .12),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConceptDetailScreen(concept: concept),
                ),
              ),
            );
          }).toList(),
        ),
        _ExpandableSection(
          label: 'WHEN IT GETS BIG',
          text: quest.scaleTwist,
          accent: const Color(0xFFBBA6FF),
        ),
        _ExpandableSection(
          label: 'WHAT YOU GIVE UP',
          text: quest.tradeoff,
          accent: const Color(0xFFFF8FAB),
        ),
        if (quest.interviewFollowup != null)
          _ExpandableSection(
            label: 'INTERVIEW CHECK',
            text: quest.interviewFollowup!,
            accent: const Color(0xFF69E3C5),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: .4),
              letterSpacing: 1,
            ),
          ),
        ),
        if (quest.sources.isNotEmpty) _SourceList(sources: quest.sources),
      ],
    );
  }
}

class _GuessResult extends StatelessWidget {
  const _GuessResult({required this.option});
  final QuestOption option;

  @override
  Widget build(BuildContext context) {
    final color = option.isCorrect
        ? const Color(0xFFC6F66A)
        : const Color(0xFFFF8FAB);
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                option.isCorrect ? Icons.check_circle : Icons.lightbulb,
                color: color,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                option.isCorrect ? 'CORRECT' : 'NOT YET',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            option.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          Text(
            option.feedback,
            style: TextStyle(
              height: 1.4,
              color: Colors.white.withValues(alpha: .78),
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorSheet extends ConsumerStatefulWidget {
  const _MentorSheet({required this.quest});
  final SideQuest quest;
  @override
  ConsumerState<_MentorSheet> createState() => _MentorSheetState();
}

class _MentorSheetState extends ConsumerState<_MentorSheet> {
  final controller = TextEditingController(text: 'Explain this like I am 10.');
  String? reply;
  String? error;
  bool loading = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configuration = ref.watch(aiConfigurationProvider);
    final provider = configuration.provider;
    final model = AiModelCatalog.find(provider, configuration.activeModel)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ask ${provider.label}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            '${model.label} for context-aware SideQuest help.',
            style: TextStyle(color: Colors.white.withValues(alpha: .58)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PromptChip(
                label: 'Explain simply',
                prompt: 'Explain this like I am 10.',
                onTap: _setPrompt,
              ),
              _PromptChip(
                label: 'Go deeper',
                prompt: 'Go deeper on the important implementation details.',
                onTap: _setPrompt,
              ),
              _PromptChip(
                label: 'Interview follow-up',
                prompt:
                    'Ask me one realistic interview follow-up. Do not answer it yet.',
                onTap: _setPrompt,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Why Kafka instead of Redis?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: loading ? null : _ask,
            child: Text(loading ? 'Thinking...' : 'Ask'),
          ),
          StreamBuilder<List<MentorMessageRow>>(
            stream: ref
                .watch(mentorRepositoryProvider)
                .watchMessages(widget.quest.id),
            builder: (context, snapshot) {
              final messages = snapshot.data ?? const <MentorMessageRow>[];
              if (messages.isEmpty && reply == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...messages
                        .take(8)
                        .map(
                          (message) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              message.content,
                              style: TextStyle(
                                height: 1.4,
                                color: message.role == 'assistant'
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: .55),
                              ),
                            ),
                          ),
                        ),
                    if (reply != null)
                      Text(reply!, style: const TextStyle(height: 1.4)),
                  ],
                ),
              );
            },
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                error!,
                style: const TextStyle(color: Color(0xFFFF8FAB)),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _ask() async {
    final question = controller.text.trim();
    if (question.isEmpty) {
      setState(() => error = 'Write a question first.');
      return;
    }
    if (question.length > 2000) {
      setState(() => error = 'Keep questions under 2,000 characters.');
      return;
    }
    final history = ref.read(mentorRepositoryProvider);
    if (await history.countRecentRequests() >= 5) {
      setState(
        () => error =
            'You have asked five questions this minute. Try again shortly.',
      );
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await history.add(
        sidequestId: widget.quest.id,
        role: 'user',
        content: question,
      );
      reply = await ref
          .read(aiMentorServiceProvider)
          .ask(
            quest: widget.quest,
            question: question,
            configuration: ref.read(aiConfigurationProvider),
          );
      await history.add(
        sidequestId: widget.quest.id,
        role: 'assistant',
        content: reply!,
      );
      reply = null;
    } on AiMentorException catch (e) {
      error = e.message;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _setPrompt(String prompt) {
    setState(() {
      controller.text = prompt;
      error = null;
    });
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({
    required this.label,
    required this.prompt,
    required this.onTap,
  });
  final String label;
  final String prompt;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) =>
      ActionChip(label: Text(label), onPressed: () => onTap(prompt));
}

class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.text,
    required this.accent,
  });
  final String label, text;
  final Color accent;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(18),
      border: Border(left: BorderSide(color: accent, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: accent,
            fontSize: 11,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            height: 1.42,
            color: Colors.white.withValues(alpha: .82),
          ),
        ),
      ],
    ),
  );
}

class _ExpandableSection extends StatelessWidget {
  const _ExpandableSection({
    required this.label,
    required this.text,
    required this.accent,
  });
  final String label, text;
  final Color accent;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(16),
      border: Border(left: BorderSide(color: accent, width: 3)),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: accent,
        collapsedIconColor: accent,
        title: Text(
          label,
          style: TextStyle(
            color: accent,
            fontSize: 11,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(17, 0, 17, 17),
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.42,
              color: Colors.white.withValues(alpha: .82),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SourceList extends StatelessWidget {
  const _SourceList({required this.sources});
  final List<String> sources;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SOURCES',
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.1,
            color: Color(0xFF9DD8FF),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        ...sources.map((source) {
          final url = sourceUrls[source];
          return ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(source, style: const TextStyle(fontSize: 13)),
            trailing: url == null
                ? null
                : const Icon(Icons.open_in_new, size: 15),
            onTap: url == null
                ? null
                : () => launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
          );
        }),
      ],
    ),
  );
}
