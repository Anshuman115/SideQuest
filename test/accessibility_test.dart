import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/ai/ai_settings_screen.dart';
import 'package:sidequest/app/home_screen.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/feed/reel_card.dart';
import 'package:sidequest/history/history_screen.dart';
import 'package:sidequest/ideas/ideas_screen.dart';
import 'package:sidequest/interview/interview_screen.dart';
import 'package:sidequest/learning/progress_repository.dart';
import 'package:sidequest/library/library_screen.dart';
import 'package:sidequest/quest/quest_screen.dart';

import 'support.dart';

Future<void> _expectUsable(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  final answered = visibleQuests.first;
  final screens = <String, Widget>{
    'quest': QuestScreen(quest: visibleQuests[1]),
    'answered quest': QuestScreen(quest: answered),
    'library': const LibraryScreen(),
    'history': const HistoryScreen(),
    'ideas': const IdeasScreen(),
    'interview': const InterviewScreen(),
    'settings': const AiSettingsScreen(),
  };

  for (final MapEntry(key: name, value: screen) in {
    ...screens,
    'Discover': const HomeScreen(),
  }.entries) {
    testWidgets('$name can be read, tapped and heard', (tester) async {
      // Tall enough to show everything, because anything cut off by a scroll
      // edge measures as too small or too faint.
      useScreenSize(tester, const Size(360, 5000));
      await loadRoboto(tester);
      final semantics = tester.ensureSemantics();
      final database = openTestDatabase();
      await ProgressRepository(
        database,
      ).recordAnswer(answered, answered.options.first);
      await pumpScreen(tester, screen, database: database);

      await _expectUsable(tester);
      semantics.dispose();
      await closeScreen(tester);
    });
  }

  for (final scale in const [1.0, 1.3, 2.0]) {
    void useSmallPhone(WidgetTester tester) {
      useScreenSize(tester, const Size(360, 640));
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }

    testWidgets('Discover works on a small phone at $scale text', (
      tester,
    ) async {
      useSmallPhone(tester);
      await loadRoboto(tester);
      final semantics = tester.ensureSemantics();
      await pumpScreen(
        tester,
        const HomeScreen(),
        database: openTestDatabase(),
      );
      await _expectUsable(tester);

      final options = tester
          .widget<ReelCard>(find.byType(ReelCard))
          .attempt
          .options;
      for (final option in options) {
        final choice = find.text(option.label);
        await tester.ensureVisible(choice);
        await tester.pumpAndSettle();
        await tester.tap(choice);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(choice),
          containsSemantics(
            label: option.label,
            isChecked: true,
            isInMutuallyExclusiveGroup: true,
          ),
        );
      }
      await tester.tap(find.text('Reveal the trade-off'));
      await tester.pumpAndSettle();
      expect(find.text(options.last.feedback), findsOneWidget);
      await _expectUsable(tester);
      semantics.dispose();
      await closeScreen(tester);
    });

    for (final MapEntry(key: name, value: screen) in screens.entries) {
      testWidgets('$name works on a small phone at $scale text', (
        tester,
      ) async {
        useSmallPhone(tester);
        await loadRoboto(tester);
        final database = openTestDatabase();
        await ProgressRepository(
          database,
        ).recordAnswer(answered, answered.options.first);
        await pumpScreen(tester, screen, database: database);

        // Building every part of the page fails the test if any part overflows.
        for (var page = 0; page < 12; page++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -450),
          );
          await tester.pumpAndSettle();
        }
        await closeScreen(tester);
      });
    }
  }
}
