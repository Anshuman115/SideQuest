import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/quest_editorial.dart';
import '../../domain/models.dart';
import '../../domain/recommendation_engine.dart';
import '../brain/brain_screen.dart';
import '../history/history_screen.dart';
import '../interview/interview_brain_screen.dart';
import '../quest/architecture_diagram.dart';
import '../quest/quest_screen.dart';
import '../quest/quest_architecture_catalog.dart';
import '../saved/saved_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final body = switch (tab) {
      0 => _Feed(onOpen: _openQuest),
      1 => const BrainScreen(),
      2 => HistoryScreen(onOpen: _openQuest),
      _ => SavedScreen(onOpen: _openQuest),
    };
    return Scaffold(
      body: SafeArea(child: body),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.hub_outlined),
            selectedIcon: Icon(Icons.hub),
            label: 'Ideas',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }

  Future<void> _openQuest(SideQuest quest) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => QuestScreen(quest: quest)));
  }
}

class _Feed extends ConsumerWidget {
  const _Feed({required this.onOpen});
  final ValueChanged<SideQuest> onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 430;
    final feed = ref.watch(rankedFeedProvider);
    final conceptStates =
        ref.watch(conceptStatesProvider).valueOrNull ??
        const <String, ConceptState>{};
    final completedQuestIds =
        ref.watch(completedQuestIdsProvider).valueOrNull ?? const <String>{};
    final allQuests =
        ref.watch(sideQuestsProvider).valueOrNull ?? const <SideQuest>[];
    final dailyIds =
        ref.watch(dailyQuestIdsProvider).valueOrNull ?? const <String>[];
    final feedById = {for (final quest in allQuests) quest.id: quest};
    final daily = dailyIds.isEmpty
        ? feed.take(3).toList()
        : dailyIds.map((id) => feedById[id]).whereType<SideQuest>().toList();
    final dailyDone = daily
        .where((quest) => completedQuestIds.contains(quest.id))
        .length;
    final rabbitHoles = feed
        .where((quest) => !daily.any((dailyQuest) => dailyQuest.id == quest.id))
        .toList();
    final reel = [...daily, ...rabbitHoles];
    return Stack(
      fit: StackFit.expand,
      children: [
        if (reel.isNotEmpty)
          _QuestReelPager(
            quests: reel,
            onPageChanged: (quest) =>
                ref.read(progressRepositoryProvider).recordSeen(quest.id),
            loadPosition: ref
                .read(progressRepositoryProvider)
                .savedFeedPosition,
            savePosition: ref.read(progressRepositoryProvider).saveFeedPosition,
            reasonFor: (quest) => _questReason(
              quest,
              dailyIds: daily.map((item) => item.id).toSet(),
              conceptStates: conceptStates,
            ),
            onReveal: (quest, choice) => ref
                .read(progressRepositoryProvider)
                .recordCompletion(
                  quest: quest,
                  selectedOption: quest.options[choice],
                ),
          )
        else
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text(
                'You are caught up. A useful review will appear when it is due.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .58),
                  height: 1.4,
                ),
              ),
            ),
          ),
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [Color(0xE6151A16), Colors.transparent],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final tiny = constraints.maxWidth < 340;
                      return Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.north_east,
                              color: Colors.black,
                            ),
                          ),
                          if (!tiny) ...[
                            const SizedBox(width: 10),
                            const Text(
                              'sidequest',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                          ],
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.search),
                            tooltip: 'Browse quests',
                            iconSize: narrow ? 20 : 24,
                            padding: EdgeInsets.zero,
                            constraints: narrow
                                ? const BoxConstraints.tightFor(
                                    width: 34,
                                    height: 34,
                                  )
                                : null,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    QuestLibraryScreen(onOpen: onOpen),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.psychology_alt_outlined),
                            tooltip: 'Interview Brain',
                            iconSize: narrow ? 20 : 24,
                            padding: EdgeInsets.zero,
                            constraints: narrow
                                ? const BoxConstraints.tightFor(
                                    width: 34,
                                    height: 34,
                                  )
                                : null,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const InterviewBrainScreen(),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined),
                            iconSize: narrow ? 20 : 24,
                            padding: EdgeInsets.zero,
                            constraints: narrow
                                ? const BoxConstraints.tightFor(
                                    width: 34,
                                    height: 34,
                                  )
                                : null,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Make one system decision at a time.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Swipe, choose, and see what the choice costs.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: .62),
                    ),
                  ),
                  const SizedBox(height: 5),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final tiny = constraints.maxWidth < 340;
                      return Row(
                        children: [
                          const Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (!tiny) ...[
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Swipe one decision',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFFC6F66A),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ] else
                            const Spacer(),
                          const SizedBox(width: 8),
                          Text(
                            '$dailyDone/${daily.length} done',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .5),
                              fontSize: 12,
                            ),
                          ),
                          if (!tiny) ...[
                            const SizedBox(width: 10),
                            const Text(
                              'Swipe up',
                              style: TextStyle(
                                color: Color(0xFFC6F66A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_up_rounded,
                              color: Color(0xFFC6F66A),
                              size: 18,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _questReason(
    SideQuest quest, {
    required Set<String> dailyIds,
    required Map<String, ConceptState> conceptStates,
  }) {
    if (dailyIds.contains(quest.id)) return 'Today';
    final now = DateTime.now();
    final due = quest.concepts.any((id) {
      final reviewAt = conceptStates[id]?.nextReviewAt;
      return reviewAt != null && !reviewAt.isAfter(now);
    });
    if (due) return 'Due review';
    final weak = quest.concepts.any((id) {
      final state = conceptStates[id];
      return state != null && state.exposures > 0 && state.mastery < .5;
    });
    if (weak) return 'Weak spot';
    final isNew = quest.concepts.every(
      (id) => (conceptStates[id]?.exposures ?? 0) == 0,
    );
    if (isNew) return 'New idea';
    return 'Next up';
  }
}

class QuestLibraryScreen extends ConsumerStatefulWidget {
  const QuestLibraryScreen({super.key, required this.onOpen});

  final ValueChanged<SideQuest> onOpen;

  @override
  ConsumerState<QuestLibraryScreen> createState() => _QuestLibraryScreenState();
}

class _QuestLibraryScreenState extends ConsumerState<QuestLibraryScreen> {
  final searchController = TextEditingController();
  String topic = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quests = ref.watch(sideQuestsProvider).valueOrNull ?? const [];
    final topics = <String>{'All', ...quests.map(_questTopic)}.toList();
    final query = searchController.text.trim().toLowerCase();
    final filtered = quests.where((quest) {
      final matchesTopic = topic == 'All' || _questTopic(quest) == topic;
      final matchesQuery =
          query.isEmpty ||
          '${quest.title} ${quest.hook} ${quest.concepts.join(' ')}'
              .toLowerCase()
              .contains(query);
      return matchesTopic && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Quest library')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          const Text(
            'Pick a real system failure.',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            '${filtered.length} of ${quests.length} quests',
            style: TextStyle(color: Colors.white.withValues(alpha: .58)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search by problem or idea',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: topics
                  .map(
                    (value) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(value),
                        selected: topic == value,
                        onSelected: (_) => setState(() => topic = value),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Text('No matching quests. Try a shorter search.'),
            )
          else
            ...filtered.map(
              (quest) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _QuestCard(
                  quest: quest,
                  accentIndex: filtered.indexOf(quest),
                  complete: false,
                  onTap: () => widget.onOpen(quest),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _questTopic(SideQuest quest) => quest.eyebrow.split(' · ').first;

class _QuestCard extends StatelessWidget {
  const _QuestCard({
    required this.quest,
    required this.accentIndex,
    required this.complete,
    required this.onTap,
  });
  final SideQuest quest;
  final int accentIndex;
  final bool complete;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    const palette = [
      Color(0xFFC6F66A),
      Color(0xFF9DD8FF),
      Color(0xFFFFBF69),
      Color(0xFFBBA6FF),
      Color(0xFFFF8FAB),
      Color(0xFF69E3C5),
    ];
    final accent = palette[accentIndex % palette.length];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF191E1A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: complete
                ? accent.withValues(alpha: .7)
                : Colors.white.withValues(alpha: .08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  quest.eyebrow,
                  style: TextStyle(
                    fontSize: 10,
                    color: accent,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (complete) Icon(Icons.check_circle, size: 18, color: accent),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              'SYSTEM PRESSURE',
              style: TextStyle(
                fontSize: 10,
                color: accent,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              questLead(quest),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 21,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'INTERVIEW PROMPT',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: .45),
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              quest.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                height: 1.3,
                color: Colors.white.withValues(alpha: .62),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'Interview drill · ${quest.estimate}',
                  style: TextStyle(color: accent, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestReelPager extends StatefulWidget {
  const _QuestReelPager({
    required this.quests,
    required this.onReveal,
    required this.loadPosition,
    required this.savePosition,
    required this.reasonFor,
    this.onPageChanged,
  });

  final List<SideQuest> quests;
  final Future<void> Function(SideQuest quest, int choice) onReveal;
  final Future<String?> Function() loadPosition;
  final Future<void> Function(String sidequestId) savePosition;
  final String Function(SideQuest quest) reasonFor;
  final ValueChanged<SideQuest>? onPageChanged;

  @override
  State<_QuestReelPager> createState() => _QuestReelPagerState();
}

class _QuestReelPagerState extends State<_QuestReelPager> {
  final controller = PageController();
  final selected = <String, int?>{};
  final revealed = <String>{};
  bool sessionMilestoneShown = false;

  @override
  void initState() {
    super.initState();
    _restorePosition();
  }

  Future<void> _restorePosition() async {
    final savedId = await widget.loadPosition();
    if (!mounted || savedId == null) return;
    final index = widget.quests.indexWhere((quest) => quest.id == savedId);
    if (index <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && controller.hasClients) controller.jumpToPage(index);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 700;
    return PageView.builder(
      controller: controller,
      scrollDirection: Axis.vertical,
      itemCount: widget.quests.length,
      onPageChanged: (index) => _pageChanged(widget.quests[index]),
      itemBuilder: (context, index) {
        final quest = widget.quests[index];
        return Padding(
          padding: EdgeInsets.fromLTRB(14, compact ? 110 : 124, 14, 14),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: _QuestReelCard(
                quest: quest,
                reason: widget.reasonFor(quest),
                position: index + 1,
                total: widget.quests.length,
                selected: selected[quest.id],
                revealed: revealed.contains(quest.id),
                onSelect: (value) => setState(() => selected[quest.id] = value),
                onReveal: () async {
                  final choice = selected[quest.id];
                  if (choice == null) return;
                  await widget.onReveal(quest, choice);
                  if (mounted) {
                    setState(() => revealed.add(quest.id));
                    if (revealed.length == 3 && !sessionMilestoneShown) {
                      sessionMilestoneShown = true;
                      _showSessionRecap(quest, choice);
                    }
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _pageChanged(SideQuest quest) {
    widget.onPageChanged?.call(quest);
    widget.savePosition(quest.id);
  }

  void _showSessionRecap(SideQuest quest, int choice) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF161C18),
      builder: (_) => SessionRecapSheet(
        takeaway: _shortTakeaway(quest.options[choice].feedback),
      ),
    );
  }
}

class _QuestReelCard extends StatelessWidget {
  const _QuestReelCard({
    required this.quest,
    required this.reason,
    required this.position,
    required this.total,
    required this.selected,
    required this.revealed,
    required this.onSelect,
    required this.onReveal,
  });

  final SideQuest quest;
  final String reason;
  final int position;
  final int total;
  final int? selected;
  final bool revealed;
  final ValueChanged<int> onSelect;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFC6F66A);
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 700;
    final narrow = size.width < 430;
    final flow = questArchitectures[quest.id];
    final showFlow = flow != null && !narrow && !compact;
    return LayoutBuilder(
      builder: (context, constraints) {
        final ultraNarrow = size.width < 350 || constraints.maxWidth < 300;
        return Container(
          padding: EdgeInsets.fromLTRB(
            ultraNarrow ? 10 : (compact ? 14 : 20),
            ultraNarrow ? 10 : (compact ? 14 : 20),
            ultraNarrow ? 10 : (compact ? 14 : 20),
            ultraNarrow ? 8 : (compact ? 12 : 18),
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF23351C), Color(0xFF161C18)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: accent.withValues(alpha: .26)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_feedTopic(quest)}  ·  20 SEC  ·  $position/$total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: accent,
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _feedEstimate(quest),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .55),
                    ),
                  ),
                ],
              ),
              SizedBox(height: ultraNarrow ? 4 : (compact ? 10 : 20)),
              if (!ultraNarrow) ...[
                const Text(
                  'PRESSURE POINT',
                  style: TextStyle(
                    color: accent,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: compact ? 5 : 8),
              ],
              Text(
                questLead(quest),
                maxLines: ultraNarrow ? 2 : (compact ? 3 : 4),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ultraNarrow
                      ? 19
                      : (compact ? 21 : (narrow ? 23 : 25)),
                  height: 1.08,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.8,
                ),
              ),
              SizedBox(height: ultraNarrow ? 6 : (compact ? 10 : 18)),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _ConceptChip(quest: quest),
                  _ReasonChip(reason: reason),
                ],
              ),
              if (flow != null && showFlow) ...[
                SizedBox(height: ultraNarrow ? 4 : 8),
                _MiniArchitectureFlow(steps: flow),
              ],
              if (flow != null && narrow && !ultraNarrow) ...[
                SizedBox(height: ultraNarrow ? 4 : 8),
                _FlowHint(stepCount: flow.length),
              ],
              SizedBox(height: ultraNarrow ? 4 : (compact ? 9 : 14)),
              Text(
                'CHOOSE ONE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .44),
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                narrow ? _compactQuestion(quest.question) : quest.question,
                maxLines: ultraNarrow ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: ultraNarrow
                      ? 14
                      : (compact ? 15 : (narrow ? 16 : 17)),
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: ultraNarrow ? 6 : (compact ? 9 : 14)),
              Expanded(
                child: ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: quest.options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 7),
                  itemBuilder: (context, index) => InkWell(
                    onTap: revealed ? null : () => onSelect(index),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 10 : 13,
                        vertical: compact ? 7 : 11,
                      ),
                      decoration: BoxDecoration(
                        color: selected == index
                            ? accent.withValues(alpha: .18)
                            : Colors.white.withValues(alpha: .07),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected == index
                              ? accent
                              : Colors.white.withValues(alpha: .1),
                        ),
                      ),
                      child: Text(
                        narrow
                            ? _compactChoice(quest.options[index].label)
                            : quest.options[index].label,
                        maxLines: narrow ? 2 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: narrow ? (compact ? 12 : 13) : 14,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (revealed) ...[
                const SizedBox(height: 10),
                Text(
                  quest.options[selected!].isCorrect
                      ? 'Good call.'
                      : 'Not yet.',
                  style: const TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  quest.options[selected!].feedback,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .75),
                    height: 1.25,
                  ),
                ),
              ],
              SizedBox(height: compact ? 8 : 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: selected == null || revealed ? null : onReveal,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    minimumSize: Size.fromHeight(compact ? 40 : 48),
                  ),
                  child: Text(
                    revealed
                        ? 'Swipe for the next one'
                        : 'Reveal the trade-off',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _compactQuestion(String question) {
  if (question.length <= 100) return question;
  final comma = question.indexOf(',');
  if (comma >= 36) return '${question.substring(0, comma).trim()}?';
  return question;
}

String _feedEstimate(SideQuest quest) {
  if (quest.estimatedSeconds <= 30) return quest.estimate;
  return '20 sec';
}

String _feedTopic(SideQuest quest) => quest.eyebrow.split(' · ').first;

String _compactChoice(String choice) {
  if (choice.length <= 64) return choice;
  final comma = choice.indexOf(',');
  if (comma >= 25 && comma <= 64) {
    return '${choice.substring(0, comma + 1).trim()}...';
  }
  return '${choice.substring(0, 61).trimRight()}...';
}

class _ConceptChip extends StatelessWidget {
  const _ConceptChip({required this.quest});

  final SideQuest quest;

  @override
  Widget build(BuildContext context) {
    final label = quest.concepts.isEmpty
        ? 'system design'
        : quest.concepts.first.replaceAll('_', ' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, color: Color(0xFFC6F66A)),
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFC6F66A).withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        reason,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFFC6F66A),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class SessionRecapSheet extends StatelessWidget {
  const SessionRecapSheet({super.key, required this.takeaway});

  final String takeaway;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFC6F66A);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.bolt_rounded, color: accent, size: 28),
            const SizedBox(height: 12),
            const Text(
              'Three decisions in',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              takeaway,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .76),
                fontSize: 16,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Keep scrolling'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _shortTakeaway(String value) {
  final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= 130) return clean;
  final sentenceEnd = clean.indexOf('.', 70);
  if (sentenceEnd > 0 && sentenceEnd <= 150) {
    return clean.substring(0, sentenceEnd + 1);
  }
  return '${clean.substring(0, 127).trimRight()}...';
}

class _MiniArchitectureFlow extends StatelessWidget {
  const _MiniArchitectureFlow({required this.steps});

  final List<ArchitectureStep> steps;

  @override
  Widget build(BuildContext context) {
    final visible = steps.take(3).toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          for (var index = 0; index < visible.length; index++) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Color(0xFF69E3C5),
                ),
              ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF69E3C5).withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF69E3C5).withValues(alpha: .25),
                  ),
                ),
                child: Text(
                  visible[index].name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF69E3C5),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlowHint extends StatelessWidget {
  const _FlowHint({required this.stepCount});

  final int stepCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.account_tree_outlined,
          size: 15,
          color: Color(0xFF69E3C5),
        ),
        const SizedBox(width: 6),
        Text(
          '$stepCount steps',
          style: const TextStyle(
            color: Color(0xFF69E3C5),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              for (var index = 0; index < stepCount; index++) ...[
                if (index > 0)
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 12,
                    color: Color(0xFF69E3C5),
                  ),
                Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF69E3C5).withValues(alpha: .16),
                    border: Border.all(
                      color: const Color(0xFF69E3C5).withValues(alpha: .4),
                    ),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Color(0xFF69E3C5),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
