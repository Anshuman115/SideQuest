import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/ai_models.dart';

class AiSettingsStore {
  AiSettingsStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _providerKey = 'ai_provider';
  static const _geminiKey = 'gemini_api_key';
  static const _groqKey = 'groq_api_key';
  static const _geminiModelKey = 'gemini_model';
  static const _groqModelKey = 'groq_model';

  Future<AiConfiguration> read() async {
    final values = await Future.wait([
      _storage.read(key: _providerKey),
      _storage.read(key: _geminiKey),
      _storage.read(key: _groqKey),
      _storage.read(key: _geminiModelKey),
      _storage.read(key: _groqModelKey),
    ]);
    return AiConfiguration(
      provider: AiProvider.fromStorage(values[0]),
      geminiApiKey: values[1],
      groqApiKey: values[2],
      geminiModel: AiModelCatalog.normalize(AiProvider.gemini, values[3]),
      groqModel: AiModelCatalog.normalize(AiProvider.groq, values[4]),
    );
  }

  Future<void> save(AiConfiguration configuration) async {
    _requireSupportedModel(AiProvider.gemini, configuration.geminiModel);
    _requireSupportedModel(AiProvider.groq, configuration.groqModel);
    await _storage.write(
      key: _providerKey,
      value: configuration.provider.storageValue,
    );
    await _writeOrDelete(_geminiKey, configuration.geminiApiKey);
    await _writeOrDelete(_groqKey, configuration.groqApiKey);
    await _storage.write(
      key: _geminiModelKey,
      value: configuration.geminiModel,
    );
    await _storage.write(key: _groqModelKey, value: configuration.groqModel);
  }

  Future<void> _writeOrDelete(String key, String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return _storage.delete(key: key);
    return _storage.write(key: key, value: normalized);
  }

  void _requireSupportedModel(AiProvider provider, String modelId) {
    if (!AiModelCatalog.supports(provider, modelId)) {
      throw ArgumentError.value(
        modelId,
        'modelId',
        'Unsupported ${provider.label} model',
      );
    }
  }
}
