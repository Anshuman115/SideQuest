import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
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
    expect(configuration.apiKey, 'groq-key');
    expect(configuration.model.id, 'openai/gpt-oss-20b');
    final gemini = configuration.accountFor(AiProvider.gemini);
    expect(gemini.apiKey, 'gemini-key');
    expect(gemini.model, AiProvider.gemini.defaultModel);
  });

  test('a retired model falls back to the default', () async {
    FlutterSecureStorage.setMockInitialValues({
      'gemini_model': 'retired-gemini-model',
    });

    final configuration = await store.read();

    expect(configuration.model, AiProvider.gemini.defaultModel);
  });

  test('clearing a key removes it from the device', () async {
    await store.write(configured(AiProvider.groq, apiKey: 'groq-key'));
    await store.write(configured(AiProvider.groq, apiKey: ''));

    expect(await const FlutterSecureStorage().readAll(), {
      'ai_provider': 'groq',
      'gemini_model': AiProvider.gemini.defaultModel.id,
      'groq_model': AiProvider.groq.defaultModel.id,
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
          aiClient((_) async => groqReply('ok')),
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

    expect(find.text('Saved. The key works.'), findsOneWidget);
    final configuration = await store.read();
    expect(configuration.provider, AiProvider.groq);
    expect(configuration.model.id, 'openai/gpt-oss-20b');
    expect(configuration.apiKey, 'groq-key');

    await tester.tap(find.text('Remove key'));
    await tester.pumpAndSettle();
    expect((await store.read()).hasKey, isFalse);
    await closeScreen(tester);
  });
}
