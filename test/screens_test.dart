import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/concept/concept_screen.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/picture.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/explore/explore_screen.dart';
import 'package:sidequest/mentor/mentor_screen.dart';
import 'package:sidequest/notebook/answered_screen.dart';
import 'package:sidequest/notebook/bookmarks.dart';
import 'package:sidequest/notebook/notebook_screen.dart';
import 'package:sidequest/pictures/picture_view.dart';
import 'package:sidequest/practice/brief.dart';
import 'package:sidequest/practice/briefs.dart';
import 'package:sidequest/practice/part_screen.dart';
import 'package:sidequest/practice/practice_screen.dart';
import 'package:sidequest/progress/day.dart';
import 'package:sidequest/progress/progress_repository.dart';
import 'package:sidequest/quest/decision_page.dart';
import 'package:sidequest/quest/result_page.dart';
import 'package:sidequest/quest/why_page.dart';
import 'package:sidequest/settings/ai_settings_screen.dart';
import 'package:sidequest/settings/settings_screen.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sidequest/ui/cover.dart';
import 'package:sidequest/ui/theme.dart';

import 'support.dart';

final _quest = quests.first;
final _lesson = Lesson(_quest, _quest.scene);

final _decide = Scaffold(
  appBar: AppBar(title: const Text('Decide')),
  body: DecisionPage(
    scene: _quest.scene,
    attempt: 0,
    notice: 'Read what happened, then decide.',
    selected: _quest.scene.best,
    onSelect: (_) {},
    onAnswer: ([_]) {},
  ),
);

final _result = Scaffold(
  appBar: AppBar(title: const Text('Result')),
  body: ResultPage(
    choice: _quest.scene.choices[1],
    best: _quest.scene.best,
    isOwn: true,
    next: 'See what works',
    onNext: () {},
    other: 'Try it again',
    onOther: () {},
    onRetrySave: () {},
  ),
);

final _screens = <String, Widget>{
  'decide': _decide,
  'result': _result,
  'why': Scaffold(
    body: WhyPage(
      lesson: _lesson,
      answer: _quest.scene.best,
      next: 'Make it harder',
      onNext: () {},
      other: 'Skip it',
      onOther: () {},
    ),
  ),
  'concept': ConceptScreen(_quest.concept),
  'explore': const ExploreScreen(),
  'topic': const DomainScreen(Domain.payments),
  'notebook': const NotebookScreen(),
  'answered': const AnsweredScreen(),
  'practice': const PracticeScreen(),
  'brief': BriefScreen(briefs.first),
  'part': PartScreen(briefs.first, Part.numbers),
  'mentor': MentorScreen(_lesson, null),
  'settings': const SettingsScreen(),
  'ai settings': const AiSettingsScreen(),
};

Future<SideQuestDatabase> _usedDatabase() async {
  final database = openTestDatabase();
  final yesterday = Day(Day.of(DateTime.now()).number - 1);
  for (final quest in quests.take(3)) {
    await ProgressRepository(
      database,
    ).add(quest.id, quest.scene.choices.first, yesterday);
  }
  await BookmarkRepository(database).toggle(_quest.id);
  return database;
}

void main() {
  for (final MapEntry(key: name, value: screen) in _screens.entries) {
    testWidgets('$name fits a small phone at normal and double text', (
      tester,
    ) async {
      await loadFonts(tester);
      useScreenSize(tester, const Size(360, 640));
      final database = await _usedDatabase();
      for (final scale in [1.0, 2.0]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpScreen(tester, screen, database: database);
        final scrollable = find.byType(Scrollable).first;
        for (var i = 0; i < 12; i++) {
          await tester.drag(scrollable, const Offset(0, -400));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull, reason: 'at $scale');
        await closeScreen(tester);
      }
    });

    testWidgets('$name can be read, tapped and heard', (tester) async {
      await loadFonts(tester);
      final semantics = tester.ensureSemantics();
      // Tall enough to show everything. Items cut off by the edge of the
      // screen would be measured as too small.
      useScreenSize(tester, const Size(400, 6000));
      final database = await _usedDatabase();
      for (final brightness in Brightness.values) {
        await pumpScreen(
          tester,
          screen,
          database: database,
          brightness: brightness,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await closeScreen(tester);
      }
      semantics.dispose();
    });
  }

  testWidgets('every topic and outcome can be read on its color', (
    tester,
  ) async {
    await loadFonts(tester);
    useScreenSize(tester, const Size(400, 3000));
    final database = await _usedDatabase();
    final covers = [
      for (final domain in Domain.values)
        CoverTheme(domain: domain, child: _decide),
      for (final verdict in Verdict.values)
        CoverTheme(domain: Domain.data, verdict: verdict, child: _result),
    ];
    for (final cover in covers) {
      for (final brightness in Brightness.values) {
        await pumpScreen(
          tester,
          cover,
          database: database,
          brightness: brightness,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await closeScreen(tester);
      }
    }
  });

  testWidgets('every picture fits a narrow phone and says what it shows', (
    tester,
  ) async {
    await loadFonts(tester);
    useScreenSize(tester, const Size(320, 900));
    for (final quest in quests) {
      final scenes = [quest.scene, quest.twist, ...quest.reviews];
      for (final picture
          in scenes
              .expand((scene) => scene.choices)
              .map((choice) => choice.picture)
              .nonNulls) {
        for (final scale in [1.0, 1.3, 2.0]) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: _Plain(picture),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${quest.id}: ${picture.caption} at $scale',
          );
        }
        expect(
          tester.getSemantics(find.byType(PictureView)).label,
          contains(picture.lines.last.text),
        );
      }
    }
  });

  testWidgets('the last row of a list clears the navigation buttons', (
    tester,
  ) async {
    useScreenSize(tester, const Size(360, 640));
    tester.view.padding = const FakeViewPadding(bottom: 48);
    for (final (screen, last) in [
      (const DomainScreen(Domain.caching), quests.lastWhere(_isCaching).title),
      (const SettingsScreen(), 'Licenses'),
    ]) {
      await pumpScreen(tester, screen, database: openTestDatabase());
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -9000));
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text(last)).dy, lessThan(640 - 48));
      await closeScreen(tester);
    }
  });

  testWidgets('search finds an idea by name and offers a way back', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ExploreScreen(),
      database: openTestDatabase(),
    );
    await tester.enterText(find.byType(TextField), 'idempotency');
    await tester.pumpAndSettle();
    expect(find.text(_quest.title), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kafak');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches "kafak".'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Payments'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('answers about removed quests are listed and do not crash', (
    tester,
  ) async {
    final database = openTestDatabase();
    await ProgressRepository(
      database,
    ).add('gone', _quest.scene.best, Day.of(DateTime.now()));
    await pumpScreen(tester, const NotebookScreen(), database: database);
    await tester.tap(find.text('Answered'));
    await tester.pumpAndSettle();
    expect(find.text('No longer in the app'), findsOneWidget);
    await closeScreen(tester);
  });
}

bool _isCaching(Quest quest) => quest.domain == Domain.caching;

class _Plain extends StatelessWidget {
  const _Plain(this.picture);
  final Picture picture;

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme(Brightness.light),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        child: SingleChildScrollView(
          child: PictureView(picture, key: ValueKey(picture)),
        ),
      ),
    ),
  );
}
