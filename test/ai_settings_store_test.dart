import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/domain/ai_models.dart';
import 'package:sidequest/services/ai_settings_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('legacy settings receive safe default models', () async {
    FlutterSecureStorage.setMockInitialValues({
      'ai_provider': 'groq',
      'gemini_api_key': 'gemini-key',
    });

    final configuration = await AiSettingsStore().read();

    expect(configuration.provider, AiProvider.groq);
    expect(configuration.geminiApiKey, 'gemini-key');
    expect(configuration.geminiModel, defaultGeminiModel);
    expect(configuration.groqModel, defaultGroqModel);
  });

  test('provider and both model selections round trip securely', () async {
    final store = AiSettingsStore();
    await store.save(
      const AiConfiguration(
        provider: AiProvider.groq,
        geminiApiKey: 'gemini-key',
        groqApiKey: 'groq-key',
        geminiModel: 'gemini-3.5-flash-lite',
        groqModel: 'openai/gpt-oss-20b',
      ),
    );

    final configuration = await store.read();

    expect(configuration.provider, AiProvider.groq);
    expect(configuration.geminiModel, 'gemini-3.5-flash-lite');
    expect(configuration.groqModel, 'openai/gpt-oss-20b');
    expect(configuration.geminiApiKey, 'gemini-key');
    expect(configuration.groqApiKey, 'groq-key');
  });

  test('stale stored model IDs fall back to supported defaults', () async {
    FlutterSecureStorage.setMockInitialValues({
      'gemini_model': 'retired-gemini-model',
      'groq_model': 'retired-groq-model',
    });

    final configuration = await AiSettingsStore().read();

    expect(configuration.geminiModel, defaultGeminiModel);
    expect(configuration.groqModel, defaultGroqModel);
  });

  test('unsupported model cannot be saved', () async {
    await expectLater(
      AiSettingsStore().save(
        const AiConfiguration(
          provider: AiProvider.gemini,
          geminiModel: 'openai/gpt-oss-20b',
        ),
      ),
      throwsArgumentError,
    );
  });
}
