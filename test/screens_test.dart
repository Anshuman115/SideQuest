import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/app/home_screen.dart';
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
import 'package:sidequest/quest/quest_flow.dart';
import 'package:sidequest/quest/quest_screen.dart';
import 'package:sidequest/quest/result_page.dart';
import 'package:sidequest/quest/why_page.dart';
import 'package:sidequest/settings/ai_settings_screen.dart';
import 'package:sidequest/settings/model_picker_screen.dart';
import 'package:sidequest/settings/settings_screen.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sidequest/ui/cover.dart';
import 'package:sidequest/ui/theme.dart';

import 'support.dart';

final _quest = quests.first;
final _lesson = Lesson(_quest, _quest.scene);
final _openQuest = quests[4];

final _decide = Scaffold(
  appBar: AppBar(title: const Text('Decide')),
  body: DecisionPage(
    scene: _quest.scene,
    attempt: 0,
    notice: 'Read what happened, then decide.',
    selected: _quest.scene.best,
    onSelect: (_) {},
    onAnswer: ([_]) {},
    onNext: () {},
  ),
);

final _answered = Scaffold(
  appBar: AppBar(title: const Text('Answered')),
  body: DecisionPage(
    scene: _quest.scene,
    attempt: 0,
    selected: null,
    answered: dontKnow,
    onSelect: (_) {},
    onAnswer: ([_]) {},
    onNext: () {},
    onRestart: () {},
  ),
);

final _result = Scaffold(
  appBar: AppBar(title: const Text('Result')),
  body: ResultPage(
    choice: _quest.scene.choices[1],
    best: _quest.scene.best,
    next: 'Next: why',
    onNext: () {},
    other: 'Try it again',
    onOther: () {},
    onRetrySave: () {},
  ),
);

final _screens = <String, Widget>{
  'quest': QuestScreen(_lesson),
  'quest at step 3': QuestScreen(Lesson(_openQuest, _openQuest.scene)),
  'decide': _decide,
  'answered question': _answered,
  'result': _result,
  'why': Scaffold(
    body: WhyPage(
      lesson: _lesson,
      answer: _quest.scene.best,
      next: 'Next: question 2',
      onNext: () {},
      other: 'Skip',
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
  'models': ModelPickerScreen(
    configured(AiProvider.custom, address: 'http://api.openai.com/v1'),
  ),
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
  await database.saveSetting(
    'place/${_openQuest.id}',
    'why|${_openQuest.scene.best.id}||',
  );
  return database;
}

void main() {
  for (final MapEntry(key: name, value: screen) in _screens.entries) {
    testWidgets('$name fits a small phone, upright and on its side', (
      tester,
    ) async {
      await loadFonts(tester);
      final database = await _usedDatabase();
      for (final (size, scale) in [
        (const Size(360, 640), 1.0),
        (const Size(360, 640), 2.0),
        (const Size(640, 360), 1.0),
        (const Size(640, 360), 2.0),
      ]) {
        useScreenSize(tester, size);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpScreen(tester, screen, database: database);
        final scrollable = find.byType(Scrollable).first;
        for (var i = 0; i < 12; i++) {
          await tester.drag(scrollable, const Offset(0, -400));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull, reason: '$size at $scale');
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

  for (final (name, screen) in [
    ('design', PartScreen(briefs.first, Part.numbers)),
    ('question', MentorScreen(_lesson, null)),
    ('key', const AiSettingsScreen()),
    ('search', const HomeScreen()),
  ]) {
    testWidgets('a $name can be typed with the phone on its side', (
      tester,
    ) async {
      useScreenSize(tester, const Size(780, 360));
      tester.view.padding = const FakeViewPadding(top: 24, left: 42);
      await pumpScreen(
        tester,
        screen,
        database: openTestDatabase(),
        overrides: [
          aiConfigurationProvider.overrideWith(_ReadyConfiguration.new),
        ],
      );
      if (screen is HomeScreen) {
        await tester.tap(find.text('Explore'));
        await tester.pumpAndSettle();
      }
      final field = find.byType(TextField);
      await scrollTo(tester, field);
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 210);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'Ten million links');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final line = tester.getRect(find.byType(EditableText).first);
      expect(line.top, greaterThanOrEqualTo(24));
      expect(line.top + 23, lessThanOrEqualTo(150));
      expect(
        find.byType(EditableText).first.hitTestable(at: Alignment.topCenter),
        findsOneWidget,
      );
      await closeScreen(tester);
    });
  }

  testWidgets('turning the phone keeps the open tab and what was typed', (
    tester,
  ) async {
    await loadFonts(tester);
    useScreenSize(tester, const Size(360, 780));
    await pumpScreen(tester, const HomeScreen(), database: openTestDatabase());
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'idempotency');
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(780, 360);
    await tester.pumpAndSettle();
    expect(find.text('idempotency'), findsOneWidget);
    expect(find.text('One payment, two taps'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('A customer pays').hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await closeScreen(tester);
  });

  testWidgets('the keyboard stays closed on the way back to a search', (
    tester,
  ) async {
    await loadFonts(tester);
    useScreenSize(tester, const Size(400, 900));
    await pumpScreen(tester, const HomeScreen(), database: openTestDatabase());
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'idempotency');
    await tester.pumpAndSettle();
    await tester.tap(find.text('One payment, two taps'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('One payment, two taps'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
    await closeScreen(tester);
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

class _ReadyConfiguration extends AiConfigurationNotifier {
  @override
  Future<AiConfiguration> build() async => configured(AiProvider.gemini);
}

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
