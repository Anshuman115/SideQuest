class AiModel {
  const AiModel({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;
}

/// Everything the app knows about a provider except its wire format, which is
/// an `AiProtocol`. The enum names are stored on the device, so they must
/// never change.
enum AiProvider {
  gemini(
    label: 'Gemini',
    keyPage: 'https://aistudio.google.com/apikey',
    models: [
      AiModel(
        id: 'gemini-3.6-flash',
        label: 'Gemini 3.6 Flash',
        description: 'Gives the most careful answers.',
      ),
      AiModel(
        id: 'gemini-3.5-flash-lite',
        label: 'Gemini 3.5 Flash-Lite',
        description: 'Faster, and uses less of your quota.',
      ),
    ],
  ),
  groq(
    label: 'Groq',
    keyPage: 'https://console.groq.com/keys',
    models: [
      AiModel(
        id: 'openai/gpt-oss-120b',
        label: 'GPT-OSS 120B',
        description: 'Gives the most careful answers.',
      ),
      AiModel(
        id: 'openai/gpt-oss-20b',
        label: 'GPT-OSS 20B',
        description: 'Faster, and uses less of your quota.',
      ),
    ],
  );

  const AiProvider({
    required this.label,
    required this.keyPage,
    required this.models,
  });

  final String label;
  final String keyPage;

  /// Only stable models that support structured output. The first is the
  /// default.
  final List<AiModel> models;

  AiModel get defaultModel => models.first;

  /// Falls back to the default because a stored model can be retired.
  AiModel modelOrDefault(String? id) =>
      models.firstWhere((model) => model.id == id, orElse: () => defaultModel);

  static AiProvider fromName(String? name) =>
      values.asNameMap()[name] ?? AiProvider.gemini;
}
