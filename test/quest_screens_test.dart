import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/history/history_screen.dart';
import 'package:sidequest/ideas/ideas_screen.dart';
import 'package:sidequest/learning/progress_repository.dart';
import 'package:sidequest/library/library_screen.dart';
import 'package:sidequest/quest/concept_screen.dart';
import 'package:sidequest/quest/quest_screen.dart';
import 'package:sidequest/saved/saved_screen.dart';
import 'package:sidequest/storage/database.dart';

import 'support.dart';

void main() {
  final quest = quests.firstWhere((quest) => quest.sources.isNotEmpty);

  testWidgets('a wrong guess is explained and opens the deeper material', (
    tester,
  ) async {
    final database = openTestDatabase();
    final wrong = quest.options.firstWhere((option) => !option.isCorrect);
    await pumpScreen(tester, QuestScreen(quest: quest), database: database);

    await scrollTo(tester, find.text(wrong.label));
    expect(find.text(quest.answer), findsNothing);
    await tester.tap(find.text(wrong.label));
    await tester.pump();
    await scrollTo(tester, find.text('Check my answer'));
    await tester.tap(find.text('Check my answer'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('NOT YET'));
    expect(find.text(wrong.feedback), findsOneWidget);
    await scrollTo(tester, find.text(quest.answer));
    final step = quest.architecture.first;
    await scrollTo(tester, find.text(step.name));
    await tester.tap(find.text(step.name));
    await tester.pumpAndSettle();
    expect(find.text(step.role), findsOneWidget);
    Navigator.of(tester.element(find.text(step.role))).pop();
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text(quest.sources.first.title));

    await closeScreen(tester);

    await pumpScreen(tester, const HistoryScreen(), database: database);
    expect(find.text('Completed · opened 1 time'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('a saved quest can be found and removed again', (tester) async {
    final database = openTestDatabase();
    await pumpScreen(tester, QuestScreen(quest: quest), database: database);
    await tester.tap(find.byIcon(Icons.bookmark_outline));
    await tester.pumpAndSettle();
    await closeScreen(tester);

    await pumpScreen(tester, const SavedScreen(), database: database);
    await tester.tap(find.text(quest.title));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text(quest.title), findsNothing);
    await closeScreen(tester);
  });

  testWidgets('the idea map lists only ideas from answered quests', (
    tester,
  ) async {
    final database = openTestDatabase();
    await pumpScreen(tester, const IdeasScreen(), database: database);
    expect(find.text('0 ideas met'), findsOneWidget);

    await ProgressRepository(
      database,
    ).recordAnswer(quest, quest.options.firstWhere((o) => o.isCorrect));
    await tester.pumpAndSettle();

    expect(find.text('${quest.concepts.length} ideas met'), findsOneWidget);
    await scrollTo(tester, find.text(quest.concepts.first.name));
    expect(find.text('strong'), findsWidgets);
    await tester.tap(find.text(quest.concepts.first.name));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.textContaining('100% answer accuracy'));
    await closeScreen(tester);
  });

  testWidgets('a concept leads to the quests that use it', (tester) async {
    await pumpScreen(
      tester,
      ConceptScreen(concept: quest.concepts.first),
      database: openTestDatabase(),
    );

    await scrollTo(tester, find.text(quest.title));
    await tester.tap(find.text(quest.title));
    await tester.pumpAndSettle();

    expect(find.byType(QuestScreen), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('history filters split opened, completed, due and saved', (
    tester,
  ) async {
    final database = openTestDatabase();
    final progress = ProgressRepository(database);
    final [opened, completed, due] = quests.take(3).toList();
    await progress.recordOpened(opened.id);
    await progress.recordOpened(completed.id);
    await progress.recordAnswer(completed, completed.options.first);
    await progress.recordOpened(due.id);
    await database.batch(
      (batch) => batch.insertAllOnConflictUpdate(database.userConceptStates, [
        for (final concept in quests.expand((quest) => quest.concepts).toSet())
          UserConceptStatesCompanion.insert(
            conceptId: concept.id,
            nextReviewAt: Value(
              due.concepts.contains(concept) ? DateTime(2020) : DateTime(2100),
            ),
          ),
      ]),
    );
    final alsoDue = [
      for (final quest in [opened, completed])
        if (quest.concepts.any(due.concepts.contains)) quest,
    ];
    await pumpScreen(tester, const HistoryScreen(), database: database);

    for (final (filter, expected) in [
      ('All', [opened, completed, due]),
      ('Completed', [completed]),
      ('Due', [due, ...alsoDue]),
      ('Saved', <Object>[]),
    ]) {
      await tester.tap(find.text(filter));
      await tester.pumpAndSettle();
      for (final quest in [opened, completed, due]) {
        expect(
          find.text(quest.title),
          expected.contains(quest) ? findsOneWidget : findsNothing,
          reason: '$filter: ${quest.id}',
        );
      }
    }
    await closeScreen(tester);
  });

  testWidgets('the library narrows by search and by topic', (tester) async {
    await pumpScreen(
      tester,
      const LibraryScreen(),
      database: openTestDatabase(),
    );
    Finder count(int matches) =>
        find.text('$matches of ${visibleQuests.length} quests');

    await tester.enterText(find.byType(TextField), quest.title.toUpperCase());
    await tester.pumpAndSettle();
    expect(count(1), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no such quest');
    await tester.pumpAndSettle();
    expect(count(0), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    final topic = visibleQuests.first.topic;
    await tester.tap(find.widgetWithText(ChoiceChip, topic));
    await tester.pumpAndSettle();
    expect(
      count(visibleQuests.where((quest) => quest.topic == topic).length),
      findsOneWidget,
    );
  });
}
