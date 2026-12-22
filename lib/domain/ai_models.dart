enum AiProvider {
  gemini,
  groq;

  String get label => switch (this) {
    AiProvider.gemini => 'Gemini',
    AiProvider.groq => 'Groq',
  };

  String get storageValue => name;

  static AiProvider fromStorage(String? value) => switch (value) {
    'groq' => AiProvider.groq,
    _ => AiProvider.gemini,
  };
}

const defaultGeminiModel = 'gemini-3.6-flash';
const defaultGroqModel = 'openai/gpt-oss-120b';

class AiModelOption {
  const AiModelOption({
    required this.id,
    required this.label,
    required this.description,
    this.recommended = false,
  });

  final String id;
  final String label;
  final String description;
  final bool recommended;
}

abstract final class AiModelCatalog {
  static const gemini = <AiModelOption>[
    AiModelOption(
      id: defaultGeminiModel,
      label: 'Gemini 3.6 Flash',
      description: 'Best feedback quality and the recommended default.',
      recommended: true,
    ),
    AiModelOption(
      id: 'gemini-3.5-flash-lite',
      label: 'Gemini 3.5 Flash-Lite',
      description: 'Faster and more economical for routine practice.',
    ),
  ];

  static const groq = <AiModelOption>[
    AiModelOption(
      id: defaultGroqModel,
      label: 'GPT-OSS 120B',
      description: 'Best feedback quality and the recommended default.',
      recommended: true,
    ),
    AiModelOption(
      id: 'openai/gpt-oss-20b',
      label: 'GPT-OSS 20B',
      description: 'Faster and more economical with structured feedback.',
    ),
  ];

  static List<AiModelOption> forProvider(AiProvider provider) =>
      switch (provider) {
        AiProvider.gemini => gemini,
        AiProvider.groq => groq,
      };

  static AiModelOption defaultFor(AiProvider provider) =>
      forProvider(provider).first;

  static AiModelOption? find(AiProvider provider, String? modelId) {
    for (final option in forProvider(provider)) {
      if (option.id == modelId) return option;
    }
    return null;
  }

  static String normalize(AiProvider provider, String? modelId) =>
      find(provider, modelId)?.id ?? defaultFor(provider).id;

  static bool supports(AiProvider provider, String modelId) =>
      find(provider, modelId) != null;
}

class AiConfiguration {
  const AiConfiguration({
    required this.provider,
    this.geminiApiKey,
    this.groqApiKey,
    this.geminiModel = defaultGeminiModel,
    this.groqModel = defaultGroqModel,
  });

  final AiProvider provider;
  final String? geminiApiKey;
  final String? groqApiKey;
  final String geminiModel;
  final String groqModel;

  String get activeApiKey => switch (provider) {
    AiProvider.gemini => geminiApiKey ?? '',
    AiProvider.groq => groqApiKey ?? '',
  };

  String get activeModel => switch (provider) {
    AiProvider.gemini => geminiModel,
    AiProvider.groq => groqModel,
  };

  bool get hasActiveKey => activeApiKey.trim().isNotEmpty;
}

class InterviewReview {
  const InterviewReview({
    required this.provider,
    required this.model,
    required this.rating,
    required this.summary,
    required this.strengths,
    required this.gaps,
    required this.incorrectAssumptions,
    required this.followUp,
    required this.reviewedAt,
  });

  final AiProvider provider;
  final String model;
  final int rating;
  final String summary;
  final List<String> strengths;
  final List<String> gaps;
  final List<String> incorrectAssumptions;
  final String followUp;
  final DateTime reviewedAt;

  String get readinessLabel => switch (rating) {
    5 => 'Interview ready',
    4 => 'Strong',
    3 => 'Developing',
    2 => 'Needs more depth',
    _ => 'Needs a rethink',
  };
}
