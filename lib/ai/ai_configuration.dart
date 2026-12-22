import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'ai_provider.dart';

final aiSettingsStoreProvider = Provider<AiSettingsStore>(
  (ref) => const AiSettingsStore(),
);

/// `main` overrides this with the stored configuration, so no screen has to
/// handle it loading.
final aiConfigurationProvider =
    NotifierProvider<AiConfigurationNotifier, AiConfiguration>(
      () => AiConfigurationNotifier(const AiConfiguration()),
    );

class AiConfigurationNotifier extends Notifier<AiConfiguration> {
  AiConfigurationNotifier(this._initial);
  final AiConfiguration _initial;

  @override
  AiConfiguration build() => _initial;

  Future<void> save(AiConfiguration configuration) async {
    await ref.read(aiSettingsStoreProvider).write(configuration);
    state = configuration;
  }
}

class AiAccount {
  const AiAccount({required this.model, this.apiKey = ''});
  final AiModel model;
  final String apiKey;
}

class AiConfiguration {
  const AiConfiguration({
    this.provider = AiProvider.gemini,
    this.accounts = const {},
  });

  final AiProvider provider;
  final Map<AiProvider, AiAccount> accounts;

  AiAccount accountFor(AiProvider provider) =>
      accounts[provider] ?? AiAccount(model: provider.defaultModel);

  String get apiKey => accountFor(provider).apiKey;
  AiModel get model => accountFor(provider).model;
  bool get hasKey => apiKey.isNotEmpty;
}

class AiSettingsStore {
  const AiSettingsStore();
  static const _storage = FlutterSecureStorage();
  static const _providerKey = 'ai_provider';
  static String _apiKeyKey(AiProvider provider) => '${provider.name}_api_key';
  static String _modelKey(AiProvider provider) => '${provider.name}_model';

  Future<AiConfiguration> read() async => AiConfiguration(
    provider: AiProvider.fromName(await _storage.read(key: _providerKey)),
    accounts: {
      for (final provider in AiProvider.values)
        provider: AiAccount(
          apiKey: await _storage.read(key: _apiKeyKey(provider)) ?? '',
          model: provider.modelOrDefault(
            await _storage.read(key: _modelKey(provider)),
          ),
        ),
    },
  );

  Future<void> write(AiConfiguration configuration) async {
    await _storage.write(key: _providerKey, value: configuration.provider.name);
    for (final provider in AiProvider.values) {
      final account = configuration.accountFor(provider);
      if (account.apiKey.isEmpty) {
        await _storage.delete(key: _apiKeyKey(provider));
      } else {
        await _storage.write(key: _apiKeyKey(provider), value: account.apiKey);
      }
      await _storage.write(key: _modelKey(provider), value: account.model.id);
    }
  }
}
