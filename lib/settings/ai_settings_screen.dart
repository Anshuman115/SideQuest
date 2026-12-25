import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_client.dart';
import '../ai/ai_configuration.dart';
import '../ai/ai_protocol.dart';
import '../ai/ai_provider.dart';
import '../ui/layout.dart';
import '../ui/links.dart';
import '../ui/option_row.dart';
import '../ui/theme.dart';

Future<void> openAiSettings(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => const AiSettingsScreen()));

class AiSettingsScreen extends ConsumerWidget {
  const AiSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(aiConfigurationProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('AI provider')),
      body: saved == null ? const SizedBox.expand() : _AiForm(saved),
    );
  }
}

class _AiForm extends ConsumerStatefulWidget {
  const _AiForm(this.saved);

  /// What was stored when the form opened.
  final AiConfiguration saved;

  @override
  ConsumerState<_AiForm> createState() => _AiFormState();
}

class _AiFormState extends ConsumerState<_AiForm> {
  late AiProvider _provider = widget.saved.provider;
  late final _accounts = {
    for (final provider in AiProvider.values)
      provider: widget.saved.accountFor(provider),
  };
  late final _key = TextEditingController(text: _account.apiKey);
  late final _address = TextEditingController(
    text: _accounts[AiProvider.custom]!.address,
  );
  late final _model = TextEditingController(
    text: _accounts[AiProvider.custom]!.model,
  );
  bool _isHidden = true;
  bool _isTesting = false;
  ({String text, bool isError})? _status;

  bool get _isCustom => _provider == AiProvider.custom;
  AiAccount get _account => _accounts[_provider]!;
  AiConfiguration get _configuration =>
      AiConfiguration(provider: _provider, accounts: {..._accounts});

  @override
  void dispose() {
    _key.dispose();
    _address.dispose();
    _model.dispose();
    super.dispose();
  }

  void _chooseProvider(AiProvider provider) => setState(() {
    _provider = provider;
    _key.text = _account.apiKey;
    _status = null;
  });

  void _chooseModel(AiModel model) => setState(() {
    _accounts[_provider] = AiAccount(model: model.id, apiKey: _account.apiKey);
    _status = null;
  });

  void _keepFields() => setState(() {
    _accounts[_provider] = AiAccount(
      model: _isCustom ? _model.text.trim() : _account.model,
      apiKey: _key.text.trim(),
      address: _isCustom ? _address.text.trim() : '',
    );
    _status = null;
  });

  Future<void> _save() async {
    final configuration = _configuration;
    setState(() {
      _isTesting = true;
      _status = null;
    });
    ({String text, bool isError}) status;
    try {
      await ref.read(aiConfigurationProvider.notifier).save(configuration);
      await ref.read(aiClientProvider).testConnection(configuration);
      status = (text: 'Saved. It works.', isError: false);
    } on AiException catch (error) {
      status = (text: error.message, isError: true);
    }
    if (mounted) {
      setState(() {
        _isTesting = false;
        _status = status;
      });
    }
  }

  Future<void> _remove() async {
    _key.clear();
    if (_isCustom) {
      _address.clear();
      _model.clear();
    }
    _keepFields();
    await ref.read(aiConfigurationProvider.notifier).save(_configuration);
    if (mounted) setState(() => _status = (text: 'Removed.', isError: false));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ReadingList(
          children: [
            const Para(
              'Everything in SideQuest works without AI. With a provider of '
              'your own you can also ask questions about a quest and have a '
              'design checked.',
              top: 8,
            ),
            const GroupTitle('Provider'),
            const SizedBox(height: 10),
            for (final provider in AiProvider.values)
              OptionRow(
                label: provider.label,
                detail: provider == AiProvider.custom
                    ? 'Any service that works like the OpenAI API'
                    : null,
                isSelected: provider == _provider,
                onTap: () => _chooseProvider(provider),
              ),
            if (_isCustom) ...[
              const GroupTitle('Address', top: 18),
              _field(
                _address,
                hint: 'https://api.openai.com/v1',
                keyboard: TextInputType.url,
              ),
              Para(
                'The provider calls this the base URL. OpenAI, OpenRouter, xAI '
                'and DeepSeek each have one. For Ollama on your computer, use '
                'the address of that computer:\nhttp://192.168.1.5:11434/v1',
                style: context.text.bodySmall,
                top: 8,
              ),
              const GroupTitle('Model'),
              _field(_model, hint: 'The exact name of the model'),
            ],
            const GroupTitle('Your key', top: 18),
            _field(
              _key,
              hint: _isCustom
                  ? 'API key, if it needs one'
                  : '${_provider.label} API key',
              isHidden: _isHidden,
              button: IconButton(
                tooltip: _isHidden ? 'Show key' : 'Hide key',
                icon: Icon(
                  _isHidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _isHidden = !_isHidden),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                children: [
                  if (_provider.keyPage case final page?)
                    TextButton(
                      onPressed: () => openLink(context, page),
                      child: const Text('Get a key'),
                    ),
                  if (_configuration.isReady)
                    TextButton(
                      onPressed: _isTesting ? null : _remove,
                      child: Text(_isCustom ? 'Remove all' : 'Remove key'),
                    ),
                ],
              ),
            ),
            Para(
              'The key is kept in the secure storage of this phone. Your '
              'questions and answers go straight to '
              '${_isCustom ? 'the address above' : _provider.label}, and only '
              'when you ask.',
              style: context.text.bodySmall,
              top: 4,
            ),
            if (!_isCustom) ...[
              const GroupTitle('Model'),
              const SizedBox(height: 10),
              for (final model in _provider.models)
                OptionRow(
                  label: model.label,
                  detail: model.description,
                  isSelected: model.id == _account.model,
                  onTap: () => _chooseModel(model),
                ),
            ],
          ],
        ),
      ),
      if (_status case final status?)
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Text(
              status.text,
              style: context.text.bodyMedium!.copyWith(
                color: status.isError
                    ? context.colors.fails
                    : context.colors.fits,
              ),
            ),
          ),
        ),
      ActionBar(
        label: _isTesting ? 'Checking...' : 'Save and check',
        onPressed: _isTesting || !_configuration.isReady ? null : _save,
      ),
    ],
  );

  Widget _field(
    TextEditingController controller, {
    required String hint,
    TextInputType? keyboard,
    bool isHidden = false,
    Widget? button,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: TextField(
      controller: controller,
      obscureText: isHidden,
      keyboardType: keyboard,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: (_) => _keepFields(),
      decoration: InputDecoration(hintText: hint, suffixIcon: button),
    ),
  );
}
