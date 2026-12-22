import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_protocol.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/mentor/mentor.dart';
import 'package:sidequest/mentor/mentor_sheet.dart';
import 'package:sidequest/storage/database.dart';

import 'support.dart';

void main() {
  final quest = quests.first;
  final configuration = configured(AiProvider.groq);

  Future<List<String>> transcript(Mentor mentor) async => [
    for (final message in await mentor.watchTranscript(quest.id).first)
      message.content,
  ];

  test('the reply is grounded in the quest and kept', () async {
    late String prompt;
    final mentor = Mentor(
      openTestDatabase(),
      aiClient((request) async {
        prompt = jsonDecode(request.body)['messages'][1]['content'] as String;
        return groqReply('It absorbs the spike.');
      }),
    );

    await mentor.ask(quest, 'Why a queue?', configuration);

    expect(
      prompt,
      allOf(contains(quest.engineering), contains('Why a queue?')),
    );
    expect(await transcript(mentor), ['Why a queue?', 'It absorbs the spike.']);
  });

  test('a long transcript shows the newest messages', () async {
    final database = openTestDatabase();
    for (var number = 1; number <= 10; number++) {
      await database
          .into(database.mentorMessages)
          .insert(
            MentorMessagesCompanion.insert(
              id: '$number',
              sidequestId: quest.id,
              role: MentorRole.assistant.name,
              content: 'Reply $number',
            ),
          );
    }

    final mentor = Mentor(database, aiClient((_) async => fail('not asked')));

    expect(await transcript(mentor), [
      for (var number = 3; number <= 10; number++) 'Reply $number',
    ]);
  });

  test('a sixth question within a minute is refused', () async {
    var requests = 0;
    final mentor = Mentor(
      openTestDatabase(),
      aiClient((_) async {
        requests++;
        return groqReply('Yes.');
      }),
    );
    for (var asked = 0; asked < 5; asked++) {
      await mentor.ask(quest, 'Question $asked', configuration);
    }

    await expectLater(
      mentor.ask(quest, 'One more', configuration),
      throwsA(isA<AiException>()),
    );
    expect(requests, 5);
  });

  test('a provider failure keeps the question', () async {
    final mentor = Mentor(
      openTestDatabase(),
      aiClient((_) async => http.Response('', 503)),
    );

    await expectLater(
      mentor.ask(quest, 'Why a queue?', configuration),
      throwsA(isA<AiException>()),
    );
    expect(await transcript(mentor), ['Why a queue?']);
  });

  testWidgets('a long conversation can be scrolled to its newest reply', (
    tester,
  ) async {
    useScreenSize(tester, const Size(360, 640));
    final replies = [
      for (var number = 1; number <= 4; number++) 'Reply $number',
    ];
    var sent = 0;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showMentorSheet(context, quest),
          child: const Text('Open'),
        ),
      ),
      database: openTestDatabase(),
      overrides: [
        aiConfigurationProvider.overrideWith(
          () => AiConfigurationNotifier(configuration),
        ),
        aiClientProvider.overrideWithValue(
          aiClient(
            (_) async => groqReply('${'Detail. ' * 60}\n${replies[sent++]}'),
          ),
        ),
      ],
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    for (final reply in replies) {
      await tester.ensureVisible(find.text('Ask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ask'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.textContaining(reply));
    }

    await closeScreen(tester);
  });
}
