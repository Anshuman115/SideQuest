import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_client.dart';
import '../ai/ai_configuration.dart';
import '../ai/ai_protocol.dart';
import '../ui/layout.dart';
import '../ui/option_row.dart';

/// Every model the person's own provider offers. Closes with the chosen name.
class ModelPickerScreen extends ConsumerStatefulWidget {
  const ModelPickerScreen(this.configuration, {super.key});
  final AiConfiguration configuration;

  @override
  ConsumerState<ModelPickerScreen> createState() => _ModelPickerScreenState();
}

class _ModelPickerScreenState extends ConsumerState<ModelPickerScreen> {
  final _search = TextEditingController();
  List<String>? _models;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    List<String>? models;
    String? error;
    try {
      models = await ref.read(aiClientProvider).models(widget.configuration);
    } on AiException catch (exception) {
      error = exception.message;
    }
    if (mounted) {
      setState(() {
        _models = models;
        _error = error;
      });
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  @override
  Widget build(BuildContext context) => WritingPage(
    appBar: AppBar(titleSpacing: 0, title: const Text('Choose a model')),
    body: ReadingList(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search, or type a name',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ..._rows(),
      ],
    ),
  );

  List<Widget> _rows() {
    final typed = _search.text.trim();
    final words = typed.toLowerCase().split(RegExp(r'\s+'));
    final models = _models ?? const [];
    final found = models.where((model) {
      final name = model.toLowerCase();
      return words.every(name.contains);
    });
    return [
      if (_error case final error?) ...[
        Semantics(liveRegion: true, child: Para(error)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _retry,
              child: const Text('Try again'),
            ),
          ),
        ),
      ] else if (_models == null)
        const Para('Loading the models...')
      else if (models.isEmpty)
        const Para('Your provider lists no models. Type the name above.'),
      for (final model in found)
        OptionRow(
          label: model,
          isSelected: model == widget.configuration.account.model,
          onTap: () => Navigator.of(context).pop(model),
        ),
      // Some servers have no list, or leave models out of it.
      if (typed.isNotEmpty && !models.contains(typed))
        LinkRow(
          title: 'Use "$typed"',
          onTap: () => Navigator.of(context).pop(typed),
        ),
    ];
  }
}
