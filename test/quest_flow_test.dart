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

class _FullDisk extends ProgressRepository {
  _FullDisk(super.database);
  bool isFull = true;

  @override
  Future<void> add(String sceneId, Choice choice, Day today) => isFull
      ? Future.error(Exception('full'))
      : super.add(sceneId, choice, today);
}

void main() {
  testWidgets('a wrong answer leads to what works, why, and a harder one', (
    tester,
  ) async {
    final database = openTestDatabase();
    await _open(tester, database);

    await _tap(tester, _wrong.text);
    await _tap(tester, 'See what happens');
    expect(find.text(_wrong.result), findsOneWidget);
    expect(find.text('Breaks'), findsOneWidget);

    await _tap(tester, 'See what works');
    expect(find.text(_quest.scene.best.result), findsOneWidget);
    await _tap(tester, 'Why this fits');
    expect(find.text(_quest.takeaway), findsOneWidget);
    expect(find.text('Comes back tomorrow, in another story.'), findsOneWidget);

    await _tap(tester, 'Make it harder');
    await _tap(tester, _quest.twist.best.text);
    await _tap(tester, 'See what happens');
    expect(find.text(_quest.twist.best.result), findsOneWidget);

    final answer = await database.select(database.answers).getSingle();
    expect((answer.sceneId, answer.choiceId), (_quest.id, _wrong.id));
    await closeScreen(tester);
  });

  testWidgets('not knowing counts as an answer', (tester) async {
    final database = openTestDatabase();
    await _open(tester, database);

    await _tap(tester, dontKnow.text);
    await _tap(tester, 'See what works');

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
    await _tap(tester, 'Why this fits');
    await _tap(tester, 'Make it harder');
    await _tap(tester, _quest.twist.best.text);
    await closeScreen(tester);

    await _open(tester, database);

    expect(find.text(_quest.twist.story), findsOneWidget);
    await _tap(tester, 'See what happens');
    expect(find.text(_quest.twist.best.result), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('back goes one step back and never undoes the answer', (
    tester,
  ) async {
    final database = openTestDatabase();
    await _open(tester, database);
    await _tap(tester, _quest.scene.best.text);
    await _tap(tester, 'See what happens');
    await _tap(tester, 'Why this fits');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_quest.scene.best.result), findsOneWidget);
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
    await database.saveSetting('place/${_quest.id}', 'why|${_wrong.id}||');
    await _open(tester, database);

    expect(find.text(_quest.scene.story), findsOneWidget);
    expect(find.text('Choose an answer'), findsOneWidget);
    await closeScreen(tester);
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
    await _tap(tester, 'Why this fits');

    expect(find.text('Make it harder'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    await closeScreen(tester);
  });
}
