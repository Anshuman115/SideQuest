import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/mentor/mentor.dart';
import 'package:sidequest/mentor/mentor_screen.dart';
import 'package:sidequest/storage/database.dart';

import 'support.dart';

final _quest = quests.first;
final _screen = MentorScreen(
  Lesson(_quest, _quest.scene),
  _quest.scene.choices.first,
);

class _SavedKey extends AiSettingsStore {
  const _SavedKey([this.provider = AiProvider.groq]);
  final AiProvider provider;

  @override
  Future<AiConfiguration> read() async => configured(
    provider,
    model: 'a/one',
    address: 'https://gateway.example/v1',
  );
}

Future<void> _ask(WidgetTester tester, String question) async {
  await tester.enterText(find.byType(TextField), question);
  await tester.pump();
  await tester.tap(find.byTooltip('Send'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('without a key it says what is needed', (tester) async {
    await pumpScreen(tester, _screen, database: openTestDatabase());
    expect(find.text('Set up AI'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await closeScreen(tester);
  });

  testWidgets('a question carries the story, the answer and earlier messages', (
    tester,
  ) async {
    final sent = <http.Request>[];
    final database = openTestDatabase();
    await pumpScreen(
      tester,
      _screen,
      database: database,
      overrides: [
        aiSettingsStoreProvider.overrideWithValue(const _SavedKey()),
        aiClientProvider.overrideWithValue(
          aiClient((request) async {
            sent.add(request);
            return chatReply('**Reply** ${sent.length}');
          }),
        ),
      ],
    );
    await _ask(tester, 'Why not a lock?');
    await _ask(tester, 'And then?');

    expect(find.text('Reply 2'), findsOneWidget);
    for (final part in [
      'The bank takes the money',
      'The learner chose: The app disables Pay',
      'Why not a lock?',
      'Reply 1',
    ]) {
      expect(sent.last.body, contains(part));
    }
    await closeScreen(tester);
  });

  testWidgets('every question about one quest is the same conversation', (
    tester,
  ) async {
    final sent = <String?>[];
    await pumpScreen(
      tester,
      _screen,
      database: openTestDatabase(),
      overrides: [
        aiSettingsStoreProvider.overrideWithValue(
          const _SavedKey(AiProvider.custom),
        ),
        aiClientProvider.overrideWithValue(
          aiClient((request) async {
            sent.add(request.headers['x-session-id']);
            return chatReply('Reply');
          }),
        ),
      ],
    );
    await _ask(tester, 'Why not a lock?');
    await _ask(tester, 'And then?');

    expect(sent, hasLength(2));
    expect(sent.first, isNotEmpty);
    expect(sent.last, sent.first);
    await closeScreen(tester);
  });

  test('a reply still arrives after leaving the screen', () async {
    final database = openTestDatabase();
    final reply = Completer<http.Response>();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        aiClientProvider.overrideWithValue(aiClient((_) => reply.future)),
      ],
    );
    addTearDown(container.dispose);
    final question = openQuestionProvider(_quest.id);
    final screen = container.listen(question, (_, _) {});
    final asking = container
        .read(question.notifier)
        .ask(_screen.lesson, null, 'Why?', configured(AiProvider.groq));
    screen.close();
    await pumpEventQueue();
    expect(container.read(question).isWaiting, isTrue);

    reply.complete(chatReply('Because.'));
    await asking;

    final stored = await database.select(database.mentorMessages).get();
    expect(stored.map((row) => row.content), ['Why?', 'Because.']);
  });

  testWidgets('a question that fails is kept and nothing is stored', (
    tester,
  ) async {
    final database = openTestDatabase();
    await pumpScreen(
      tester,
      _screen,
      database: database,
      overrides: [
        aiSettingsStoreProvider.overrideWithValue(const _SavedKey()),
        aiClientProvider.overrideWithValue(
          aiClient((_) async => http.Response('', 503)),
        ),
      ],
    );
    await _ask(tester, 'Why not a lock?');

    expect(find.text('Groq is unavailable right now.'), findsOneWidget);
    expect(find.text('Why not a lock?'), findsOneWidget);
    expect(await database.select(database.mentorMessages).get(), isEmpty);
    await closeScreen(tester);
  });
}
