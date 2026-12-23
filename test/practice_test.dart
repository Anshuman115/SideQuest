import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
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

final _reply = {
  'checks': [
    for (final _ in _points) {'coverage': 'partly', 'note': 'You hint at it.'},
  ],
};

class _SavedKey extends AiSettingsStore {
  const _SavedKey();
  @override
  Future<AiConfiguration> read() async => configured(AiProvider.groq);
}

/// Asks AI to check an answer, does [meanwhile], and returns what is stored.
Future<int> _checksAfter(
  WidgetTester tester,
  Future<void> Function() meanwhile,
) async {
  useScreenSize(tester, const Size(400, 2000));
  final database = openTestDatabase();
  final response = Completer<http.Response>();
  await pumpScreen(
    tester,
    PartScreen(_brief, Part.needs),
    database: database,
    overrides: [
      aiSettingsStoreProvider.overrideWithValue(const _SavedKey()),
      aiClientProvider.overrideWithValue(aiClient((_) => response.future)),
    ],
  );
  await tester.enterText(find.byType(TextField), 'Create and open links.');
  await tester.pumpAndSettle();
  await tester.tap(find.text('Compare with the checklist'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Check it with Groq'));
  await tester.pump();
  await meanwhile();
  response.complete(chatReply(jsonEncode(_reply)));
  await tester.pumpAndSettle(const Duration(seconds: 1));
  final checks = await database.select(database.designChecks).get();
  await closeScreen(tester);
  return checks.length;
}

Future<List<PointCheck>> _check(Object? reply) => _checkText(jsonEncode(reply));

Future<List<PointCheck>> _checkText(String reply) => DesignChecker(
  aiClient((_) async => chatReply(reply)),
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

  testWidgets('an AI check is kept after leaving', (tester) async {
    final kept = await _checksAfter(tester, () => closeScreen(tester));
    expect(kept, _points.length);
  });

  testWidgets('an AI check of older text is thrown away', (tester) async {
    final kept = await _checksAfter(
      tester,
      () => tester.enterText(find.byType(TextField), 'Something else.'),
    );
    expect(kept, 0);
  });

  test('a check inside a code fence and other words is still read', () async {
    final checks = await _checkText(
      'Here it is:\n```json\n${jsonEncode(_reply)}\n```\nGood luck!',
    );

    expect(checks, hasLength(_points.length));
  });

  test('AI checks every point with a reason', () async {
    final checks = await _check(_reply);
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
