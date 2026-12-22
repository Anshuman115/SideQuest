import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/ai/ai_protocol.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/practice/brief.dart';
import 'package:sidequest/practice/briefs.dart';
import 'package:sidequest/practice/design_checker.dart';
import 'package:sidequest/practice/design_repository.dart';
import 'package:sidequest/practice/part_screen.dart';

import 'support.dart';

final _brief = briefs.first;
final _points = _brief.tasks[Part.needs]!.points;

Future<List<PointCheck>> _check(Object? reply) => DesignChecker(
  aiClient((_) async => groqReply(jsonEncode(reply))),
).check(_brief, Part.needs, 'Answer', configured(AiProvider.groq));

void main() {
  testWidgets('an answer and its ticks are kept', (tester) async {
    useScreenSize(tester, const Size(400, 2000));
    final database = openTestDatabase();
    final screen = PartScreen(_brief, Part.needs);
    await pumpScreen(tester, screen, database: database);
    await tester.enterText(find.byType(TextField), 'Create and open links.');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compare with the checklist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_points.first.text));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await closeScreen(tester);

    final designs = DesignRepository(database);
    final answers = await database.select(database.designAnswers).get();
    expect(answers.single.content, 'Create and open links.');
    final checks = await database.select(database.designChecks).get();
    expect(checks.single.coverage, Coverage.covered.name);
    await tester.runAsync(
      () async => expect(await designs.watchAnswers().first, hasLength(1)),
    );

    await pumpScreen(tester, screen, database: database);
    expect(find.text('What a good answer covers'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('text typed just before leaving is saved', (tester) async {
    final database = openTestDatabase();
    await pumpScreen(
      tester,
      PartScreen(_brief, Part.needs),
      database: database,
    );
    await tester.enterText(find.byType(TextField), 'Last words');
    await closeScreen(tester);

    final answers = await database.select(database.designAnswers).get();
    expect(answers.single.content, 'Last words');
  });

  test('AI checks every point with a reason', () async {
    final checks = await _check({
      'checks': [
        for (final _ in _points)
          {'coverage': 'partly', 'note': 'You hint at it.'},
      ],
    });
    expect(checks, hasLength(_points.length));
    expect(checks.first.coverage, Coverage.partly);
    expect(checks.first.note, 'You hint at it.');
  });

  test('a reply with missing points or unknown words is refused', () async {
    for (final reply in [
      {'checks': <Object>[]},
      {
        'checks': [
          for (final _ in _points) {'coverage': 'great', 'note': ''},
        ],
      },
      'text',
    ]) {
      await expectLater(_check(reply), throwsA(isA<AiException>()));
    }
  });
}
