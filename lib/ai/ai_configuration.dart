import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'ai_provider.dart';
import 'openai_protocol.dart';

final aiSettingsStoreProvider = Provider<AiSettingsStore>(
  (ref) => const AiSettingsStore(),
);

final aiConfigurationProvider =
    AsyncNotifierProvider<AiConfigurationNotifier, AiConfiguration>(
      AiConfigurationNotifier.new,
    );

class AiConfigurationNotifier extends AsyncNotifier<AiConfiguration> {
  @override
  Future<AiConfiguration> build() => ref.watch(aiSettingsStoreProvider).read();

  Future<void> save(AiConfiguration configuration) async {
    await ref.read(aiSettingsStoreProvider).write(configuration);
    state = AsyncData(configuration);
  }
}

class AiAccount {
  const AiAccount({required this.model, this.apiKey = '', this.address = ''});

  /// The provider's own name for the model.
  final String model;
  final String apiKey;

  /// Only for [AiProvider.custom].
  final String address;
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

  AiAccount get account => accountFor(provider);

  /// A server at home often needs no key.
  bool get isReady => provider == AiProvider.custom
      ? account.address.isNotEmpty && account.model.isNotEmpty
      : account.apiKey.isNotEmpty;

  /// What messages call the provider.
  String get label => provider == AiProvider.custom
      ? chatEndpoint(account.address)?.host ?? 'Your provider'
      : provider.label;
}

class AiSettingsStore {
  const AiSettingsStore();
  static const _storage = FlutterSecureStorage();
  static const _providerKey = 'ai_provider';
  static String _apiKeyKey(AiProvider provider) => '${provider.name}_api_key';
  static String _modelKey(AiProvider provider) => '${provider.name}_model';
  static const _addressKey = 'custom_address';

  Future<AiConfiguration> read() async => AiConfiguration(
    provider: AiProvider.fromName(await _storage.read(key: _providerKey)),
    accounts: {
      for (final provider in AiProvider.values)
        provider: AiAccount(
          apiKey: await _storage.read(key: _apiKeyKey(provider)) ?? '',
          model: provider.modelOrDefault(
            await _storage.read(key: _modelKey(provider)),
          ),
          address: provider == AiProvider.custom
              ? await _storage.read(key: _addressKey) ?? ''
              : '',
        ),
    },
  );

  Future<void> write(AiConfiguration configuration) async {
    await _storage.write(key: _providerKey, value: configuration.provider.name);
    for (final provider in AiProvider.values) {
      final account = configuration.accountFor(provider);
      await _put(_apiKeyKey(provider), account.apiKey);
      await _put(_modelKey(provider), account.model);
    }
    await _put(
      _addressKey,
      configuration.accountFor(AiProvider.custom).address,
    );
  }

  Future<void> _put(String key, String value) => value.isEmpty
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value);
}
