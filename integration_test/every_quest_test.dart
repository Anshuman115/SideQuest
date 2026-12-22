import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sidequest/app/home_screen.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/main.dart' as app;
import 'package:sidequest/quest/quest_screen.dart';
import 'package:sidequest/ui/layout.dart';

/// Opens and answers every quest on a real phone, the way a person would.
/// It uses the real database, so run it on a phone with nothing to lose:
/// `flutter test integration_test`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every quest can be finished', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Explore'));

    for (final domain in Domain.values) {
      await _tap(tester, find.text(domain.label));
      for (final quest in quests.where((quest) => quest.domain == domain)) {
        debugPrint('Quest ${quest.id}');
        await _tap(tester, find.text(quest.title));
        await _finishQuest(tester, quest);
        for (final review in quest.reviews) {
          openQuest(
            tester.element(find.byType(HomeScreen, skipOffstage: false)),
            Lesson(quest, review),
          );
          await tester.pumpAndSettle();
          await _answer(tester, review, review.choices.last);
          await _readWhy(tester, quest);
          await _tap(tester, find.text('Done'));
        }
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  }, timeout: Timeout.none);
}

Future<void> _finishQuest(WidgetTester tester, Quest quest) async {
  await _answer(tester, quest.scene, quest.scene.choices.first);
  await _readWhy(tester, quest);
  await _tap(tester, find.text('Make it harder'));
  final wrong = quest.twist.choices.firstWhere(
    (choice) => choice.verdict != Verdict.fits,
  );
  await _choose(tester, quest.twist, wrong);
  expect(find.text(quest.twist.best.result), findsOneWidget);
  await _tap(tester, find.text('Done'));
}

/// Answers [scene] and goes on to the page that explains it.
Future<void> _answer(WidgetTester tester, Scene scene, Choice choice) async {
  await _choose(tester, scene, choice);
  if (choice.verdict != Verdict.fits) {
    await _tap(tester, find.text('See what works'));
    expect(find.text(scene.best.result), findsOneWidget);
  }
  await _tap(tester, find.text('Why this fits'));
}

Future<void> _choose(WidgetTester tester, Scene scene, Choice choice) async {
  expect(find.text(scene.story), findsOneWidget);
  await _tap(tester, find.text(choice.text));
  await _tap(tester, find.text('See what happens'));
  expect(find.text(choice.result), findsOneWidget);
}

Future<void> _readWhy(WidgetTester tester, Quest quest) async {
  expect(find.text(quest.takeaway), findsOneWidget);
  for (final row in quest.why) {
    await _tap(tester, find.text(row.question));
    expect(find.text(row.answer), findsOneWidget);
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (find.byType(ReadingList).evaluate().isNotEmpty &&
      finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
  }
  await tester.ensureVisible(finder.last);
  await tester.pumpAndSettle();
  await tester.tap(finder.last);
  await tester.pumpAndSettle();
}
