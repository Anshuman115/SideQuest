import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_settings_screen.dart';
import '../content/side_quest.dart';
import '../interview/interview_screen.dart';
import '../learning/progress_repository.dart';
import '../library/library_screen.dart';
import '../quest/save_answer.dart';
import '../ui/palette.dart';
import 'feed.dart';
import 'feed_repository.dart';
import 'reel_card.dart';
import 'session_recap.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider).valueOrNull;
    final history = ref.watch(questHistoryProvider).valueOrNull ?? const [];
    return Column(
      children: [
        _Header(
          progress: feed == null
              ? ''
              : '${feed.doneToday(history)}/${feed.today.length} done',
        ),
        if (feed != null)
          Expanded(
            child: feed.cards.isEmpty ? const _CaughtUp() : _Reel(feed: feed),
          ),
      ],
    );
  }
}

class _CaughtUp extends StatelessWidget {
  const _CaughtUp();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Text(
        'You are caught up. A useful review will appear when it is due.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Palette.white(.58), height: 1.4),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.progress});
  final String progress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _Logo(),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'sidequest',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
            ),
            _HeaderAction(
              icon: Icons.search,
              tooltip: 'Browse quests',
              open: (_) => const LibraryScreen(),
            ),
            _HeaderAction(
              icon: Icons.psychology_alt_outlined,
              tooltip: 'Interview Brain',
              open: (_) => const InterviewScreen(),
            ),
            _HeaderAction(
              icon: Icons.settings_outlined,
              tooltip: 'AI Settings',
              open: (_) => const AiSettingsScreen(),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            children: [
              const Text(
                'Today',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Swipe up for the next one',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Palette.lime,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                progress,
                style: TextStyle(color: Palette.white(.62), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(11),
    ),
    child: const Icon(Icons.north_east, color: Colors.black),
  );
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.open,
  });
  final IconData icon;
  final String tooltip;
  final WidgetBuilder open;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon),
    tooltip: tooltip,
    onPressed: () =>
        Navigator.of(context).push(MaterialPageRoute(builder: open)),
  );
}

class _Reel extends ConsumerStatefulWidget {
  const _Reel({required this.feed});
  final Feed feed;

  @override
  ConsumerState<_Reel> createState() => _ReelState();
}

class _ReelState extends ConsumerState<_Reel> {
  late final controller = PageController(initialPage: widget.feed.startIndex);
  late final attempts = {
    for (final card in widget.feed.cards) card.quest.id: card.attempt,
  };
  int answeredThisVisit = 0;

  @override
  void initState() {
    super.initState();
    // The page view reports only later pages, not the one it starts on.
    _savePosition(widget.feed.cards[widget.feed.startIndex].quest);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.feed.cards;
    return PageView.builder(
      controller: controller,
      scrollDirection: Axis.vertical,
      itemCount: cards.length,
      onPageChanged: (index) => _savePosition(cards[index].quest),
      itemBuilder: (context, index) {
        final FeedCard(:quest, :reason) = cards[index];
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: _SwipePastEdge(
                onSwipe: (pages) => controller.animateToPage(
                  (index + pages).clamp(0, cards.length - 1),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                ),
                child: ReelCard(
                  quest: quest,
                  reason: reason,
                  position: '${index + 1}/${cards.length}',
                  attempt: attempts[quest.id]!,
                  onSelect: (choice) => _select(quest, choice),
                  onReveal: () => _reveal(quest),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _savePosition(SideQuest quest) =>
      ref.read(feedRepositoryProvider).savePosition(quest.id);

  void _select(SideQuest quest, QuestOption choice) {
    setState(() => attempts[quest.id] = attempts[quest.id]!.choose(choice));
    ref.read(progressRepositoryProvider).saveDraft(quest.id, choice);
  }

  void _reveal(SideQuest quest) {
    final attempt = attempts[quest.id]!.answer();
    final choice = attempt.choice!;
    setState(() => attempts[quest.id] = attempt);
    if (attempt.counts) saveAnswer(context, ref, quest, choice);
    if (++answeredThisVisit == decisionsBeforeRecap) {
      showSessionRecap(context, choice.feedback);
    }
  }
}

/// Turns the page when a swipe starts at the edge of a card's scrolling
/// choices. Flutter gives the whole drag to the inner list, so without this a
/// swipe that starts on the choices could never leave the card.
class _SwipePastEdge extends StatefulWidget {
  const _SwipePastEdge({required this.onSwipe, required this.child});

  /// Called with 1 for the next page and -1 for the previous one.
  final ValueChanged<int> onSwipe;
  final Widget child;

  @override
  State<_SwipePastEdge> createState() => _SwipePastEdgeState();
}

class _SwipePastEdgeState extends State<_SwipePastEdge> {
  bool startedAtTop = false;
  bool startedAtBottom = false;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            startedAtTop = notification.metrics.extentBefore == 0;
            startedAtBottom = notification.metrics.extentAfter == 0;
          } else if (notification is OverscrollNotification) {
            if (startedAtBottom && notification.overscroll > 0) {
              widget.onSwipe(1);
            } else if (startedAtTop && notification.overscroll < 0) {
              widget.onSwipe(-1);
            }
          }
          return false;
        },
        child: widget.child,
      );
}
