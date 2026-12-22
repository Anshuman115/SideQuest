import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'ai_client.dart';
import 'ai_configuration.dart';
import 'ai_protocol.dart';
import 'ai_provider.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  late AiProvider provider;
  late final Map<AiProvider, AiModel> models;
  late final Map<AiProvider, TextEditingController> keys;
  bool testing = false;
  ({String text, bool isError})? status;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(aiConfigurationProvider);
    provider = saved.provider;
    models = {
      for (final provider in AiProvider.values)
        provider: saved.accountFor(provider).model,
    };
    keys = {
      for (final provider in AiProvider.values)
        provider: TextEditingController(
          text: saved.accountFor(provider).apiKey,
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in keys.values) {
      controller.dispose();
    }
    super.dispose();
  }

  AiConfiguration get _edited => AiConfiguration(
    provider: provider,
    accounts: {
      for (final provider in AiProvider.values)
        provider: AiAccount(
          model: models[provider]!,
          apiKey: keys[provider]!.text.trim(),
        ),
    },
  );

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
          style: TextStyle(color: Palette.white(.62), height: 1.4),
        ),
        const SizedBox(height: 18),
        SegmentedButton<AiProvider>(
          segments: [
            for (final provider in AiProvider.values)
              ButtonSegment(
                value: provider,
                label: Text(provider.label),
                icon: Icon(switch (provider) {
                  AiProvider.gemini => Icons.auto_awesome,
                  AiProvider.groq => Icons.bolt,
                }),
              ),
          ],
          selected: {provider},
          onSelectionChanged: (selection) => setState(() {
            provider = selection.single;
            status = null;
          }),
        ),
        const SizedBox(height: 20),
        _ModelChooser(
          provider: provider,
          selected: models[provider]!,
          onChanged: (model) => setState(() {
            models[provider] = model;
            status = null;
          }),
        ),
        const SizedBox(height: 12),
        Text(
          'Only stable models that support structured interview feedback are '
          'shown.',
          style: TextStyle(
            color: Palette.white(.62),
            fontSize: 12,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 24),
        for (final each in AiProvider.values) ...[
          _KeySection(
            provider: each,
            controller: keys[each]!,
            active: each == provider,
          ),
          const SizedBox(height: 18),
        ],
        Panel(
          padding: 14,
          radius: 14,
          child: Text(
            'Keys are stored in this device Keychain or Keystore and sent '
            'directly to the selected provider. SideQuest has no server. '
            'A personal key sent directly from the phone can still be extracted '
            'from a compromised '
            'device, so use personal keys with conservative quotas.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Palette.white(.58),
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
          onPressed: testing ? null : _test,
          icon: testing
              ? const ButtonSpinner()
              : const Icon(Icons.network_check),
          label: Text(
            testing ? 'Testing ${provider.label}...' : 'Test ${provider.label}',
          ),
        ),
        if (status case final status?)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              status.text,
              style: TextStyle(
                color: status.isError ? Palette.pink : Palette.lime,
              ),
            ),
          ),
      ],
    ),
  );

  Future<void> _save() async {
    final configuration = _edited;
    await ref.read(aiConfigurationProvider.notifier).save(configuration);
    _report(
      'Saved. ${configuration.provider.label} with '
      '${configuration.model.label} is now active.',
    );
  }

  Future<void> _test() async {
    final configuration = _edited;
    final label = configuration.provider.label;
    if (!configuration.hasKey) {
      _report('Enter a $label API key first.', isError: true);
      return;
    }
    setState(() {
      testing = true;
      status = null;
    });
    try {
      await ref.read(aiClientProvider).testConnection(configuration);
      _report('$label ${configuration.model.label} connection successful.');
    } on AiException catch (error) {
      _report(error.message, isError: true);
    } finally {
      if (mounted) setState(() => testing = false);
    }
  }

  void _report(String text, {bool isError = false}) {
    if (mounted) setState(() => status = (text: text, isError: isError));
  }
}

class _ModelChooser extends StatelessWidget {
  const _ModelChooser({
    required this.provider,
    required this.selected,
    required this.onChanged,
  });
  final AiProvider provider;
  final AiModel selected;
  final ValueChanged<AiModel> onChanged;

  @override
  Widget build(BuildContext context) => Panel(
    borderColor: Palette.white(.08),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${provider.label} model',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<AiModel>(
          key: ValueKey(provider),
          // The replacement, `initialValue`, needs a newer Flutter SDK than
          // the one this app is built with.
          // ignore: deprecated_member_use
          value: selected,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Model',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final model in provider.models)
              DropdownMenuItem(
                value: model,
                child: Text(
                  model == provider.defaultModel
                      ? '${model.label} (Recommended)'
                      : model.label,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (model) => onChanged(model!),
        ),
        const SizedBox(height: 10),
        Text(
          selected.description,
          style: TextStyle(color: Palette.white(.58), height: 1.35),
        ),
        const SizedBox(height: 4),
        Text(
          selected.id,
          style: TextStyle(color: Palette.white(.62), fontSize: 12),
        ),
      ],
    ),
  );
}

class _KeySection extends StatefulWidget {
  const _KeySection({
    required this.provider,
    required this.controller,
    required this.active,
  });
  final AiProvider provider;
  final TextEditingController controller;
  final bool active;

  @override
  State<_KeySection> createState() => _KeySectionState();
}

class _KeySectionState extends State<_KeySection> {
  bool obscure = true;

  @override
  Widget build(BuildContext context) => Panel(
    borderColor: widget.active
        ? Palette.lime.withValues(alpha: .6)
        : Palette.white(.08),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${widget.provider.label} API key',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (widget.active) const SectionLabel('ACTIVE', size: 10),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          widget.provider.keyHint,
          style: TextStyle(color: Palette.white(.58), height: 1.35),
        ),
        TextButton(
          onPressed: () => launchUrl(
            Uri.parse(widget.provider.keyPage),
            mode: LaunchMode.externalApplication,
          ),
          child: const Text('Open key page'),
        ),
        TextField(
          controller: widget.controller,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'API key',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: obscure ? 'Show key' : 'Hide key',
              icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => obscure = !obscure),
            ),
          ),
        ),
      ],
    ),
  );
}
