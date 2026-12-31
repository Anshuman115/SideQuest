import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/progress/day.dart';
import 'package:sidequest/progress/progress_repository.dart';
import 'package:sidequest/reminders/reminder.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sidequest/today/today_screen.dart';

import 'support.dart';

final _today = Day.of(DateTime.now());

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _finishQuest(WidgetTester tester, String last) async {
  await _tap(tester, "I don't know");
  await _tap(tester, 'Next: why');
  if (last == 'Skip') return _tap(tester, last);
  await _tap(tester, 'Next: question 2');
  await _tap(tester, "I don't know");
  await _tap(tester, last);
}

void main() {
  testWidgets(
    'the first launch shows the payment quest, and three make a day',
    (tester) async {
      useScreenSize(tester, const Size(400, 3000));
      await pumpScreen(
        tester,
        const TodayScreen(),
        database: openTestDatabase(),
      );
      expect(find.text(quests.first.scene.story), findsOneWidget);

      await _finishQuest(tester, 'Next quest');
      await _finishQuest(tester, 'Skip');
      await _finishQuest(tester, 'Finish');

      expect(find.text('Done for today'), findsOneWidget);
      expect(find.text(quests.first.takeaway), findsOneWidget);
      expect(find.text('Comes back tomorrow.'), findsNWidgets(3));
      expect(
        find.textContaining('${quests.length - 3} more quests'),
        findsOneWidget,
      );
      await closeScreen(tester);
    },
  );

  testWidgets('keeping going lasts until the person stops, also after a '
      'restart', (tester) async {
    useScreenSize(tester, const Size(400, 3000));
    final database = openTestDatabase();
    await pumpScreen(tester, const TodayScreen(), database: database);
    for (var i = 0; i < 3; i++) {
      await _finishQuest(tester, 'Skip');
    }
    await _tap(tester, 'Keep going');
    await _finishQuest(tester, 'Next quest');
    expect(find.text("I don't know"), findsOneWidget);
    await closeScreen(tester);

    await pumpScreen(tester, const TodayScreen(), database: database);
    await _finishQuest(tester, 'Next quest');
    await _finishQuest(tester, 'Stop for today');
    expect(find.text('Done for today'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets(
    'stopping after one quest is a finished day, also after a restart',
    (tester) async {
      useScreenSize(tester, const Size(400, 3000));
      final database = openTestDatabase();
      await pumpScreen(tester, const TodayScreen(), database: database);

      await _finishQuest(tester, 'Stop for today');

      expect(find.text('Done for today'), findsOneWidget);
      await closeScreen(tester);

      await pumpScreen(tester, const TodayScreen(), database: database);
      expect(find.text('Done for today'), findsOneWidget);
      await closeScreen(tester);
    },
  );

  testWidgets('a double tap on the last button does not start another quest', (
    tester,
  ) async {
    useScreenSize(tester, const Size(400, 3000));
    await pumpScreen(tester, const TodayScreen(), database: openTestDatabase());
    await _tap(tester, "I don't know");
    await _tap(tester, 'Next: why');
    await _tap(tester, 'Next: question 2');
    await _tap(tester, "I don't know");
    final button = tester.getCenter(find.text('Stop for today'));
    await tester.tapAt(button);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(button);
    await tester.pumpAndSettle();

    expect(find.text('Done for today'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('a started quest is still there after a restart', (tester) async {
    useScreenSize(tester, const Size(400, 3000));
    final database = openTestDatabase();
    await pumpScreen(tester, const TodayScreen(), database: database);
    await _finishQuest(tester, 'Skip');
    await _tap(tester, "I don't know");
    final title = tester.widget<Text>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Text))
          .first,
    );
    await closeScreen(tester);

    await pumpScreen(tester, const TodayScreen(), database: database);

    expect(find.text('Not sure yet.'), findsOneWidget);
    expect(find.text(title.data!), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('an idea comes back the next day in a new story', (tester) async {
    useScreenSize(tester, const Size(400, 3000));
    final database = openTestDatabase();
    final quest = quests.first;
    await ProgressRepository(
      database,
    ).add(quest.id, quest.scene.best, Day(_today.number - 1));

    await pumpScreen(tester, const TodayScreen(), database: database);

    expect(find.text('Review'), findsOneWidget);
    expect(find.text(quest.reviews.first.story), findsOneWidget);
    await closeScreen(tester);
  });

  test('reminders skip today once something was answered', () async {
    final database = openTestDatabase();
    final phone = FakeNotifications();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        notificationsProvider.overrideWithValue(phone),
      ],
    );
    addTearDown(container.dispose);
    container.listen(learningRecordProvider, (_, _) {});
    await container.read(answersProvider.future);
    final reminder = container.read(reminderProvider.notifier);

    await reminder.turnOn(const TimeOfDay(hour: 23, minute: 59));
    final now = DateTime.now();
    expect(phone.planned, hasLength(14));
    expect(phone.planned.first.day, now.day);

    await container
        .read(progressRepositoryProvider)
        .add(quests.first.id, quests.first.scene.best, _today);
    await pumpEventQueue();
    await reminder.refresh();
    expect(phone.planned, hasLength(13));
    expect(phone.planned.first.day, isNot(now.day));

    await reminder.turnOff();
    expect(phone.planned, isEmpty);
  });
}
