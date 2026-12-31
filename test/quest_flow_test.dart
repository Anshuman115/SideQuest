import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/progress/day.dart';
import 'package:sidequest/progress/progress_repository.dart';
import 'package:sidequest/quest/quest_flow.dart';
import 'package:sidequest/quest/quest_screen.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sidequest/ui/option_row.dart';

import 'support.dart';

final _quest = quests.first;
final _lesson = Lesson(_quest, _quest.scene);
final _wrong = _quest.scene.choice('button-disabled')!;

Future<void> _open(WidgetTester tester, SideQuestDatabase database) async {
  useScreenSize(tester, const Size(400, 3000));
  await pumpScreen(tester, QuestScreen(_lesson), database: database);
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

List<String> _choicesOnScreen(WidgetTester tester) => [
  for (final row in tester.widgetList<OptionRow>(find.byType(OptionRow)))
    row.label,
];

class _FullDisk extends ProgressRepository {
  _FullDisk(super.database);
  bool isFull = true;

  @override
  Future<void> add(String sceneId, Choice choice, Day today) => isFull
      ? Future.error(Exception('full'))
      : super.add(sceneId, choice, today);
}

void main() {
  testWidgets('a wrong answer shows what works, then why, then question 2', (
    tester,
  ) async {
    final database = openTestDatabase();
    await _open(tester, database);

    await _tap(tester, _wrong.text);
    await _tap(tester, 'See what happens');
    expect(find.text(_wrong.result), findsOneWidget);
    expect(find.text('Breaks'), findsOneWidget);
    expect(find.text(_quest.scene.best.result), findsOneWidget);

    await _tap(tester, 'Next: why');
    expect(find.text(_quest.takeaway), findsOneWidget);
    expect(find.text('Comes back tomorrow, in another story.'), findsOneWidget);

    await _tap(tester, 'Next: question 2');
    await _tap(tester, _quest.twist.best.text);
    await _tap(tester, 'See what happens');
    expect(find.text(_quest.twist.best.result), findsOneWidget);

    final answer = await database.select(database.answers).getSingle();
    expect((answer.sceneId, answer.choiceId), (_quest.id, _wrong.id));
    await closeScreen(tester);
  });

  testWidgets('every answer goes through the same steps', (tester) async {
    for (final choice in [..._quest.scene.choices, dontKnow]) {
      await _open(tester, openTestDatabase());
      expect(find.text('Step 1 of 5: Question 1'), findsOneWidget);
      await _tap(tester, choice.text);
      if (choice != dontKnow) await _tap(tester, 'See what happens');
      expect(find.text('Step 2 of 5: What happens'), findsOneWidget);
      expect(find.text(_quest.scene.best.result), findsOneWidget);
      await _tap(tester, 'Next: why');
      expect(find.text('Step 3 of 5: Why'), findsOneWidget);
      await _tap(tester, 'Next: question 2');
      expect(find.text('Step 4 of 5: Question 2'), findsOneWidget);
      await _tap(tester, dontKnow.text);
      expect(find.text('Step 5 of 5: What happens'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      await closeScreen(tester);
    }
  });

  testWidgets('a quest left on the old best answer page still opens', (
    tester,
  ) async {
    final database = openTestDatabase();
    await ProgressRepository(
      database,
    ).add(_quest.id, _wrong, Day.of(DateTime.now()));
    await database.saveSetting('place/${_quest.id}', 'best|${_wrong.id}||');
    await _open(tester, database);

    expect(find.text(_wrong.result), findsOneWidget);
    expect(find.text(_quest.scene.best.result), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('not knowing counts as an answer', (tester) async {
    final database = openTestDatabase();
    await _open(tester, database);

    await _tap(tester, dontKnow.text);

    final answer = await database.select(database.answers).getSingle();
    expect(answer.verdict, Verdict.breaks);
    await closeScreen(tester);
  });

  testWidgets('closing the app keeps the step and the marked choice', (
    tester,
  ) async {
    final database = openTestDatabase();
    await _open(tester, database);
    await _tap(tester, _quest.scene.best.text);
    await _tap(tester, 'See what happens');
    await _tap(tester, 'Next: why');
    await _tap(tester, 'Next: question 2');
    await _tap(tester, _quest.twist.best.text);
    await closeScreen(tester);

    await _open(tester, database);

    expect(find.text(_quest.twist.story), findsOneWidget);
    await _tap(tester, 'See what happens');
    expect(find.text(_quest.twist.best.result), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('back goes through every step and never undoes an answer', (
    tester,
  ) async {
    final database = openTestDatabase();
    for (final back in [
      () => tester.tap(find.byTooltip('Previous step')),
      () => tester.binding.handlePopRoute(),
    ]) {
      await _open(tester, database);
      if (find.text('Try it again').evaluate().isNotEmpty) {
        await _tap(tester, 'Try it again');
      }
      final order = _choicesOnScreen(tester);
      await _tap(tester, _wrong.text);
      await _tap(tester, 'See what happens');
      await _tap(tester, 'Next: why');
      await _tap(tester, 'Next: question 2');
      await _tap(tester, _quest.twist.best.text);
      await _tap(tester, 'See what happens');
      final answers = await database.select(database.answers).get();

      for (final step in [
        'Step 4 of 5: Question 2',
        'Step 3 of 5: Why',
        'Step 2 of 5: What happens',
        'Step 1 of 5: Question 1',
      ]) {
        await back();
        await tester.pumpAndSettle();
        expect(find.text(step), findsOneWidget);
      }
      expect(find.byTooltip('Previous step'), findsNothing);
      expect(_choicesOnScreen(tester), order);

      // An answered question can be read, not answered again.
      expect(find.text(dontKnow.text), findsNothing);
      await _tap(tester, _quest.scene.best.text);
      await _tap(tester, 'See what happens');
      expect(find.text(_wrong.result), findsOneWidget);
      expect(
        await database.select(database.answers).get(),
        hasLength(answers.length),
      );
      await closeScreen(tester);
    }
  });

  testWidgets('a bar opens its step, up to the next open question', (
    tester,
  ) async {
    final database = openTestDatabase();
    await _open(tester, database);
    expect(find.bySemanticsLabel(RegExp('^Go to step')), findsNothing);
    await _tap(tester, dontKnow.text);
    await _tap(tester, 'Next: why');
    await _tap(tester, 'Next: question 2');
    await _tap(tester, _quest.twist.best.text);
    expect(find.bySemanticsLabel(RegExp('^Go to step 5')), findsNothing);

    await tester.tap(find.bySemanticsLabel('Go to step 1: Question 1'));
    await tester.pumpAndSettle();
    expect(find.text('You chose "I don\'t know".'), findsOneWidget);
    await closeScreen(tester);

    // The choice marked in question 2 is still there, also after a restart.
    await _open(tester, database);
    expect(find.text('Step 1 of 5: Question 1'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Go to step 4: Question 2'));
    await tester.pumpAndSettle();
    await _tap(tester, 'See what happens');
    expect(find.text(_quest.twist.best.result), findsOneWidget);
    expect(await database.select(database.answers).get(), hasLength(1));
    await closeScreen(tester);
  });

  testWidgets('an answered quest opens on that answer and can be tried again', (
    tester,
  ) async {
    final database = openTestDatabase();
    await ProgressRepository(
      database,
    ).add(_quest.id, _wrong, Day.of(DateTime.now()));
    await _open(tester, database);

    expect(find.text(_wrong.result), findsOneWidget);
    await _tap(tester, 'Try it again');
    expect(find.text(_quest.scene.story), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('an answer that no longer exists says the quest has changed', (
    tester,
  ) async {
    final database = openTestDatabase();
    const old = Choice(
      'gone',
      'Old.',
      verdict: Verdict.fits,
      result: 'Old.',
      because: 'Old.',
    );
    await ProgressRepository(
      database,
    ).add(_quest.id, old, Day.of(DateTime.now()));
    await _open(tester, database);

    expect(
      find.text('This quest has changed since you answered it.'),
      findsOneWidget,
    );
    await closeScreen(tester);
  });

  testWidgets('an answer that could not be saved can be saved again', (
    tester,
  ) async {
    useScreenSize(tester, const Size(400, 3000));
    final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final progress = _FullDisk(database);
    await pumpScreen(
      tester,
      QuestScreen(_lesson),
      database: database,
      overrides: [progressRepositoryProvider.overrideWithValue(progress)],
    );
    await _tap(tester, _wrong.text);
    await _tap(tester, 'See what happens');
    expect(find.text('Your answer was not saved.'), findsOneWidget);

    progress.isFull = false;
    await _tap(tester, 'Try again');

    expect(find.text('Your answer was not saved.'), findsNothing);
    expect(await database.select(database.answers).get(), hasLength(1));
    await closeScreen(tester);
  });

  testWidgets('a story that is due again asks, whatever page it was left on', (
    tester,
  ) async {
    final database = openTestDatabase();
    final yesterday = Day(Day.of(DateTime.now()).number - 1);
    await ProgressRepository(database).add(_quest.id, _wrong, yesterday);
    for (final step in ['why', 'decide']) {
      await database.saveSetting('place/${_quest.id}', '$step|${_wrong.id}||');
      await _open(tester, database);

      expect(find.text(_quest.scene.story), findsOneWidget);
      expect(find.text('Choose an answer'), findsOneWidget);
      await closeScreen(tester);
    }
  });

  test('an answer that could not be saved outlives the screen', () async {
    final database = openTestDatabase();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        progressRepositoryProvider.overrideWithValue(_FullDisk(database)),
      ],
    );
    addTearDown(container.dispose);
    final flow = questFlowProvider(_quest.id);
    final screen = container.listen(flow, (_, _) {});
    await container.read(flow.future);
    await container.read(flow.notifier).answer(_wrong);
    screen.close();
    await pumpEventQueue();

    expect(container.read(flow).requireValue.isUnsaved, isTrue);
  });

  testWidgets('a double tap does not press the next page too', (tester) async {
    await _open(tester, openTestDatabase());
    await _tap(tester, _wrong.text);
    final button = tester.getCenter(find.text('See what happens'));
    await tester.tapAt(button);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(button + const Offset(80, 0));
    await tester.pumpAndSettle();

    expect(find.text(_wrong.result), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('a review skips the harder question', (tester) async {
    useScreenSize(tester, const Size(400, 3000));
    final review = _quest.reviews.first;
    await pumpScreen(
      tester,
      QuestScreen(Lesson(_quest, review)),
      database: openTestDatabase(),
    );
    await _tap(tester, review.best.text);
    await _tap(tester, 'See what happens');
    expect(find.text('Step 2 of 3: What happens'), findsOneWidget);
    await _tap(tester, 'Next: why');

    expect(find.text('Next: question 2'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    await closeScreen(tester);
  });
}
