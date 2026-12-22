import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/side_quest.dart';
import 'package:sidequest/feed/feed.dart';
import 'package:sidequest/feed/feed_repository.dart';
import 'package:sidequest/feed/feed_screen.dart';
import 'package:sidequest/feed/reel_card.dart';
import 'package:sidequest/history/history_screen.dart';
import 'package:sidequest/learning/progress_repository.dart';
import 'package:sidequest/learning/quest_attempt.dart';
import 'package:sidequest/library/library_screen.dart';

import 'support.dart';

SideQuest _visibleQuest(WidgetTester tester) =>
    tester.widget<ReelCard>(find.byType(ReelCard)).quest;

Future<void> _swipe(WidgetTester tester) async {
  await tester.fling(find.byType(PageView), const Offset(0, -400), 2000);
  await tester.pumpAndSettle();
}

Future<void> _answer(WidgetTester tester) async {
  final choice = find.text(_visibleQuest(tester).options.first.label);
  await tester.ensureVisible(choice);
  await tester.pumpAndSettle();
  await tester.tap(choice);
  await tester.pump();
  await tester.tap(find.text('Reveal the trade-off'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an answered card stays on screen with its explanation', (
    tester,
  ) async {
    useScreenSize(tester, const Size(390, 844));
    await pumpScreen(tester, const FeedScreen(), database: openTestDatabase());

    for (var card = 1; card <= 5; card++) {
      final quest = _visibleQuest(tester);
      await _answer(tester);
      if (card == 3) {
        await tester.tap(find.text('Keep scrolling'));
        await tester.pumpAndSettle();
      }
      expect(_visibleQuest(tester), quest);
      expect(find.text(quest.options.first.feedback), findsOneWidget);
      await _swipe(tester);
    }

    expect(find.text('3/3 done'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('returning to the feed resumes at the last card', (tester) async {
    final database = openTestDatabase();
    await pumpScreen(tester, const FeedScreen(), database: database);
    await _swipe(tester);
    await _swipe(tester);
    final last = _visibleQuest(tester);
    await closeScreen(tester);

    await pumpScreen(tester, const FeedScreen(), database: database);

    expect(_visibleQuest(tester), last);
    await closeScreen(tester);
  });

  testWidgets('history has answered cards but not the ones swiped past', (
    tester,
  ) async {
    final database = openTestDatabase();
    await pumpScreen(tester, const FeedScreen(), database: database);
    await _swipe(tester);
    final answered = _visibleQuest(tester);
    await _answer(tester);
    await closeScreen(tester);

    await pumpScreen(tester, const HistoryScreen(), database: database);

    expect(find.text('Opened · not answered yet'), findsNothing);
    expect(find.text(answered.title), findsOneWidget);
    expect(find.text('Completed · opened 1 time'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('a finished quest leaves the feed on the next visit', (
    tester,
  ) async {
    final database = openTestDatabase();
    final planned = quests.take(3).map((quest) => quest.id);
    await FeedRepository(
      database,
    ).dailyPlan(DateTime.now(), choose: () => planned);
    final finished = quests[10];
    await ProgressRepository(
      database,
    ).recordAnswer(finished, finished.options.first);

    await pumpScreen(tester, const FeedScreen(), database: database);

    expect(find.text('0/3 done'), findsOneWidget);
    expect(
      find.textContaining('1/${visibleQuests.length - 1}', findRichText: true),
      findsOneWidget,
    );
    await closeScreen(tester);
  });

  testWidgets('the header stays usable when the feed cannot load', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const FeedScreen(),
      database: openTestDatabase(),
      overrides: [
        feedProvider.overrideWith((ref) => throw StateError('unreadable')),
      ],
    );

    await tester.tap(find.byTooltip('Browse quests'));
    await tester.pumpAndSettle();

    expect(find.byType(LibraryScreen), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets(
    'swiping back on the first card stays there',
    (tester) async {
      useScreenSize(tester, const Size(360, 640));
      await pumpScreen(
        tester,
        const FeedScreen(),
        database: openTestDatabase(),
      );
      final first = _visibleQuest(tester);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 200),
      );
      await tester.pumpAndSettle();

      expect(_visibleQuest(tester), first);
      await closeScreen(tester);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  test("the day's plan is chosen once and lasts until midnight", () async {
    final repository = FeedRepository(openTestDatabase());
    Future<List<String>> planAt(DateTime time, List<String> choice) =>
        repository.dailyPlan(time, choose: () => choice);

    expect(await planAt(DateTime(2026, 7, 31, 9), ['a', 'b']), ['a', 'b']);
    expect(await planAt(DateTime(2026, 7, 31, 23, 59), ['c']), ['a', 'b']);
    expect(await planAt(DateTime(2026, 8, 1), ['c']), ['c']);
  });

  test("only today's answers to today's quests count as done", () {
    final now = DateTime(2026, 7, 31, 9);
    final feed = Feed(
      openedAt: now,
      today: quests.take(3).toList(),
      cards: const [],
      startIndex: 0,
    );
    QuestHistoryEntry entry(int quest, DateTime? completedAt) =>
        QuestHistoryEntry(
          questId: quests[quest].id,
          reopenCount: 0,
          completedAt: completedAt,
        );

    expect(
      feed.doneToday([
        entry(0, now),
        entry(1, DateTime(2026, 7, 24)),
        entry(2, null),
        entry(3, now),
      ]),
      1,
    );
  });

  testWidgets('on a small phone every choice can be reached and swiped past', (
    tester,
  ) async {
    useScreenSize(tester, const Size(360, 640));
    await pumpScreen(tester, const FeedScreen(), database: openTestDatabase());
    final quest = _visibleQuest(tester);
    final choices = find.byType(SingleChildScrollView);
    Future<void> drag(double distance) async {
      await tester.drag(choices, Offset(0, distance));
      await tester.pumpAndSettle();
    }

    final last = tester
        .widget<ReelCard>(find.byType(ReelCard))
        .attempt
        .options
        .last;
    await drag(-2000);
    expect(_visibleQuest(tester), quest);
    await tester.tap(find.text(last.label));
    await tester.pump();
    await tester.tap(find.text('Reveal the trade-off'));
    await tester.pumpAndSettle();
    expect(
      tester
          .getRect(choices)
          .overlaps(tester.getRect(find.text(last.feedback))),
      isTrue,
    );

    // The result is the last thing on the card, so this is already the end.
    await drag(-100);
    expect(_visibleQuest(tester), isNot(quest));

    await drag(100);
    expect(_visibleQuest(tester), quest);
    await closeScreen(tester);
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(1024, 900)]) {
    testWidgets('every card fits a ${size.width} by ${size.height} screen', (
      tester,
    ) async {
      useScreenSize(tester, size);
      await loadRoboto(tester);
      for (final quest in quests) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(fontFamily: 'Roboto'),
            home: Padding(
              padding: const EdgeInsets.fromLTRB(14, 134, 14, 94),
              child: Material(
                child: ReelCard(
                  quest: quest,
                  reason: 'Due review',
                  position: '10/58',
                  attempt: QuestAttempt(
                    options: quest.options,
                    choice: quest.options.first,
                    isAnswered: true,
                  ),
                  onSelect: (_) {},
                  onReveal: () {},
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: quest.id);
      }
    });
  }
}
