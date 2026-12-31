import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/settings/ai_settings_screen.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const store = AiSettingsStore();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('settings saved by earlier versions still load', () async {
    FlutterSecureStorage.setMockInitialValues({
      'ai_provider': 'groq',
      'gemini_api_key': 'gemini-key',
      'groq_api_key': 'groq-key',
      'groq_model': 'openai/gpt-oss-20b',
    });

    final configuration = await store.read();

    expect(configuration.provider, AiProvider.groq);
    expect(configuration.account.apiKey, 'groq-key');
    expect(configuration.account.model, 'openai/gpt-oss-20b');
    final gemini = configuration.accountFor(AiProvider.gemini);
    expect(gemini.apiKey, 'gemini-key');
    expect(gemini.model, AiProvider.gemini.defaultModel);
  });

  test('a retired model falls back to the default', () async {
    FlutterSecureStorage.setMockInitialValues({
      'gemini_model': 'retired-gemini-model',
    });

    final configuration = await store.read();

    expect(configuration.account.model, AiProvider.gemini.defaultModel);
  });

  test('clearing a key removes it from the device', () async {
    await store.write(configured(AiProvider.groq, apiKey: 'groq-key'));
    await store.write(configured(AiProvider.groq, apiKey: ''));

    expect(await const FlutterSecureStorage().readAll(), {
      'ai_provider': 'groq',
      'gemini_model': AiProvider.gemini.defaultModel,
      'groq_model': AiProvider.groq.defaultModel,
    });
  });

  testWidgets('saving keeps the provider, model and key', (tester) async {
    useScreenSize(tester, const Size(400, 1600));
    await pumpScreen(
      tester,
      const AiSettingsScreen(),
      database: openTestDatabase(),
      overrides: [
        aiClientProvider.overrideWithValue(
          aiClient((_) async => chatReply('ok')),
        ),
      ],
    );

    await tester.tap(find.text('Groq'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GPT-OSS 20B'));
    await tester.enterText(find.byType(TextField), ' groq-key ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save and check'));
    await tester.pumpAndSettle();

    expect(find.text('Saved. It works.'), findsOneWidget);
    final configuration = await store.read();
    expect(configuration.provider, AiProvider.groq);
    expect(configuration.account.model, 'openai/gpt-oss-20b');
    expect(configuration.account.apiKey, 'groq-key');

    await tester.tap(find.text('Remove key'));
    await tester.pumpAndSettle();
    expect((await store.read()).isReady, isFalse);
    await closeScreen(tester);
  });

  testWidgets('a model that is not in the list can be typed', (tester) async {
    useScreenSize(tester, const Size(400, 1600));
    await pumpScreen(
      tester,
      const AiSettingsScreen(),
      database: openTestDatabase(),
      overrides: [
        aiClientProvider.overrideWithValue(
          aiClient((_) async => http.Response('', 404)),
        ),
      ],
    );
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'https://gateway.example',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Choose a model'));
    await tester.pumpAndSettle();
    expect(find.textContaining('It often ends in /v1.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'my-model');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use "my-model"'));
    await tester.pumpAndSettle();

    expect(find.text('my-model'), findsOneWidget);
    expect(find.text('Save and check'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('another server is kept, works without a key, and can go', (
    tester,
  ) async {
    useScreenSize(tester, const Size(400, 1600));
    await pumpScreen(
      tester,
      const AiSettingsScreen(),
      database: openTestDatabase(),
      overrides: [
        aiClientProvider.overrideWithValue(
          aiClient(
            (request) async => request.method == 'GET'
                ? http.Response(
                    '{"data": [{"id": "llama3.2"}, {"id": "qwen3"}]}',
                    200,
                  )
                : chatReply('ok'),
          ),
        ),
      ],
    );
    final save = find.widgetWithText(FilledButton, 'Save and check');

    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(fields.at(0), 'http://192.168.1.5:11434/v1');
    await tester.pumpAndSettle();
    expect(save, findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Choose a model'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'LLAMA');
    await tester.pumpAndSettle();
    expect(find.text('qwen3'), findsNothing);
    await tester.tap(find.text('llama3.2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gemini'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Saved. It works.'), findsOneWidget);
    final configuration = await store.read();
    expect(configuration.label, '192.168.1.5');
    expect(configuration.account.model, 'llama3.2');

    await tester.tap(find.text('Remove all'));
    await tester.pumpAndSettle();
    expect((await store.read()).isReady, isFalse);
    expect(find.text('llama3.2'), findsNothing);
    await closeScreen(tester);
  });
}
