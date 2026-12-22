import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../domain/ai_models.dart';
import '../../services/ai_provider_client.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController geminiController;
  late final TextEditingController groqController;
  late AiProvider selectedProvider;
  late String selectedGeminiModel;
  late String selectedGroqModel;
  bool obscureGemini = true;
  bool obscureGroq = true;
  bool testing = false;
  String? status;
  bool statusIsError = false;

  @override
  void initState() {
    super.initState();
    final configuration = ref.read(aiConfigurationProvider);
    geminiController = TextEditingController(
      text: configuration.geminiApiKey ?? '',
    );
    groqController = TextEditingController(
      text: configuration.groqApiKey ?? '',
    );
    selectedProvider = configuration.provider;
    selectedGeminiModel = configuration.geminiModel;
    selectedGroqModel = configuration.groqModel;
  }

  @override
  void dispose() {
    geminiController.dispose();
    groqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AI Settings')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Choose your AI provider',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Text(
          'The selected provider reviews Interview Brain answers and powers '
          'the SideQuest mentor.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: .62),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        SegmentedButton<AiProvider>(
          segments: AiProvider.values
              .map(
                (provider) => ButtonSegment<AiProvider>(
                  value: provider,
                  label: Text(provider.label),
                  icon: Icon(
                    provider == AiProvider.gemini
                        ? Icons.auto_awesome
                        : Icons.bolt,
                  ),
                ),
              )
              .toList(),
          selected: {selectedProvider},
          onSelectionChanged: (selection) => setState(() {
            selectedProvider = selection.first;
            status = null;
          }),
        ),
        const SizedBox(height: 20),
        _ModelChooser(
          provider: selectedProvider,
          selectedModel: _selectedModel,
          onChanged: (model) => setState(() {
            if (selectedProvider == AiProvider.gemini) {
              selectedGeminiModel = model;
            } else {
              selectedGroqModel = model;
            }
            status = null;
          }),
        ),
        const SizedBox(height: 12),
        Text(
          'Only stable models that support structured interview feedback are '
          'shown.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: .48),
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 24),
        _ProviderKeySection(
          title: 'Gemini API key',
          description: 'Create a personal key in Google AI Studio.',
          controller: geminiController,
          obscure: obscureGemini,
          selected: selectedProvider == AiProvider.gemini,
          onToggleVisibility: () =>
              setState(() => obscureGemini = !obscureGemini),
          onOpenKeys: () => launchUrl(
            Uri.parse('https://aistudio.google.com/apikey'),
            mode: LaunchMode.externalApplication,
          ),
        ),
        const SizedBox(height: 18),
        _ProviderKeySection(
          title: 'Groq API key',
          description: 'Create a personal key in Groq Console.',
          controller: groqController,
          obscure: obscureGroq,
          selected: selectedProvider == AiProvider.groq,
          onToggleVisibility: () => setState(() => obscureGroq = !obscureGroq),
          onOpenKeys: () => launchUrl(
            Uri.parse('https://console.groq.com/keys'),
            mode: LaunchMode.externalApplication,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF191E1A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'Keys are stored in this device Keychain or Keystore and sent '
            'directly to the selected provider. SideQuest has no server. '
            'A personal key sent directly from the phone can still be extracted '
            'from a compromised '
            'device, so use personal keys with conservative quotas.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.white.withValues(alpha: .58),
            ),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: testing ? null : _save,
          child: const Text('Save AI settings'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: testing ? null : _testSelectedProvider,
          icon: testing
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.network_check),
          label: Text(
            testing
                ? 'Testing ${selectedProvider.label}...'
                : 'Test ${selectedProvider.label}',
          ),
        ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              status!,
              style: TextStyle(
                color: statusIsError
                    ? const Color(0xFFFF8FAB)
                    : const Color(0xFFC6F66A),
              ),
            ),
          ),
      ],
    ),
  );

  AiConfiguration get _formConfiguration => AiConfiguration(
    provider: selectedProvider,
    geminiApiKey: geminiController.text.trim(),
    groqApiKey: groqController.text.trim(),
    geminiModel: selectedGeminiModel,
    groqModel: selectedGroqModel,
  );

  String get _selectedModel => switch (selectedProvider) {
    AiProvider.gemini => selectedGeminiModel,
    AiProvider.groq => selectedGroqModel,
  };

  Future<void> _save() async {
    final configuration = _formConfiguration;
    await ref.read(aiSettingsStoreProvider).save(configuration);
    ref.read(aiConfigurationProvider.notifier).state = configuration;
    if (!mounted) return;
    setState(() {
      final model = AiModelCatalog.find(
        configuration.provider,
        configuration.activeModel,
      )!;
      status =
          'Saved. ${configuration.provider.label} with ${model.label} '
          'is now active.';
      statusIsError = false;
    });
  }

  Future<void> _testSelectedProvider() async {
    final configuration = _formConfiguration;
    if (!configuration.hasActiveKey) {
      setState(() {
        status = 'Enter a ${selectedProvider.label} API key first.';
        statusIsError = true;
      });
      return;
    }
    setState(() {
      testing = true;
      status = null;
    });
    try {
      await ref.read(aiMentorServiceProvider).testConnection(configuration);
      if (!mounted) return;
      setState(() {
        final model = AiModelCatalog.find(
          configuration.provider,
          configuration.activeModel,
        )!;
        status =
            '${selectedProvider.label} ${model.label} connection '
            'successful.';
        statusIsError = false;
      });
    } on AiMentorException catch (error) {
      if (!mounted) return;
      setState(() {
        status = error.message;
        statusIsError = true;
      });
    } finally {
      if (mounted) setState(() => testing = false);
    }
  }
}

class _ModelChooser extends StatelessWidget {
  const _ModelChooser({
    required this.provider,
    required this.selectedModel,
    required this.onChanged,
  });

  final AiProvider provider;
  final String selectedModel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = AiModelCatalog.forProvider(provider);
    final selected = AiModelCatalog.find(provider, selectedModel)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF191E1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${provider.label} model',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(provider),
            // Keep compatibility with the older Flutter SDK used by the app.
            // ignore: deprecated_member_use
            value: selectedModel,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Model',
              border: OutlineInputBorder(),
            ),
            items: options
                .map(
                  (option) => DropdownMenuItem<String>(
                    value: option.id,
                    child: Text(
                      option.recommended
                          ? '${option.label} (Recommended)'
                          : option.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onChanged(value);
            },
          ),
          const SizedBox(height: 10),
          Text(
            selected.description,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .58),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            selected.id,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .38),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderKeySection extends StatelessWidget {
  const _ProviderKeySection({
    required this.title,
    required this.description,
    required this.controller,
    required this.obscure,
    required this.selected,
    required this.onToggleVisibility,
    required this.onOpenKeys,
  });

  final String title;
  final String description;
  final TextEditingController controller;
  final bool obscure;
  final bool selected;
  final VoidCallback onToggleVisibility;
  final VoidCallback onOpenKeys;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: selected
            ? const Color(0xFFC6F66A).withValues(alpha: .6)
            : Colors.white.withValues(alpha: .08),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (selected)
              const Text(
                'ACTIVE',
                style: TextStyle(
                  color: Color(0xFFC6F66A),
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: TextStyle(
            color: Colors.white.withValues(alpha: .58),
            height: 1.35,
          ),
        ),
        TextButton(onPressed: onOpenKeys, child: const Text('Open key page')),
        TextField(
          controller: controller,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'API key',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: onToggleVisibility,
            ),
          ),
        ),
      ],
    ),
  );
}
