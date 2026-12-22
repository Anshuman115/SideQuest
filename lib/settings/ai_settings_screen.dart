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
  bool _isHidden = true;
  bool _isTesting = false;
  ({String text, bool isError})? _status;

  AiAccount get _account => _accounts[_provider]!;

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  void _chooseProvider(AiProvider provider) => setState(() {
    _keepKey();
    _provider = provider;
    _key.text = _account.apiKey;
    _status = null;
  });

  void _chooseModel(AiModel model) => setState(() {
    _accounts[_provider] = AiAccount(model: model, apiKey: _account.apiKey);
    _status = null;
  });

  void _keepKey() => _accounts[_provider] = AiAccount(
    model: _account.model,
    apiKey: _key.text.trim(),
  );

  Future<void> _save() async {
    _keepKey();
    final configuration = AiConfiguration(
      provider: _provider,
      accounts: {..._accounts},
    );
    setState(() {
      _isTesting = true;
      _status = null;
    });
    ({String text, bool isError}) status;
    try {
      await ref.read(aiConfigurationProvider.notifier).save(configuration);
      await ref.read(aiClientProvider).testConnection(configuration);
      status = (text: 'Saved. The key works.', isError: false);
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

  Future<void> _removeKey() async {
    _key.clear();
    _keepKey();
    await ref
        .read(aiConfigurationProvider.notifier)
        .save(AiConfiguration(provider: _provider, accounts: {..._accounts}));
    if (mounted) {
      setState(() => _status = (text: 'Key removed.', isError: false));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ReadingList(
          children: [
            const Para(
              'Everything in SideQuest works without AI. With your own key you '
              'can also ask questions about a quest and have a design checked.',
              top: 8,
            ),
            const GroupTitle('Provider'),
            const SizedBox(height: 4),
            for (final provider in AiProvider.values)
              OptionRow(
                label: provider.label,
                isSelected: provider == _provider,
                onTap: () => _chooseProvider(provider),
              ),
            const GroupTitle('Your key'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: TextField(
                controller: _key,
                obscureText: _isHidden,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => setState(() => _status = null),
                decoration: InputDecoration(
                  hintText: '${_provider.label} API key',
                  suffixIcon: IconButton(
                    tooltip: _isHidden ? 'Show key' : 'Hide key',
                    icon: Icon(
                      _isHidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _isHidden = !_isHidden),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                children: [
                  TextButton(
                    onPressed: () => openLink(context, _provider.keyPage),
                    child: const Text('Get a key'),
                  ),
                  if (_account.apiKey.isNotEmpty)
                    TextButton(
                      onPressed: _isTesting ? null : _removeKey,
                      child: const Text('Remove key'),
                    ),
                ],
              ),
            ),
            Para(
              'The key is kept in the secure storage of this phone. Your '
              'questions and answers go straight to ${_provider.label}, and '
              'only when you ask.',
              style: context.text.bodySmall,
              top: 4,
            ),
            const GroupTitle('Model'),
            const SizedBox(height: 4),
            for (final model in _provider.models)
              OptionRow(
                label: model.label,
                detail: model.description,
                isSelected: model.id == _account.model.id,
                onTap: () => _chooseModel(model),
              ),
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
        label: _isTesting ? 'Checking the key...' : 'Save and check',
        onPressed: _isTesting || _key.text.trim().isEmpty ? null : _save,
      ),
    ],
  );
}
