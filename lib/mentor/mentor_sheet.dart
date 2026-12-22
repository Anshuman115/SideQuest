import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_configuration.dart';
import '../ai/ai_protocol.dart';
import '../content/side_quest.dart';
import '../ui/palette.dart';
import 'mentor.dart';

Future<void> showMentorSheet(BuildContext context, SideQuest quest) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.surface,
      builder: (_) => _MentorSheet(quest: quest),
    );

const _suggestions = {
  'Explain simply': 'Explain this like I am 10.',
  'Go deeper': 'Go deeper on the important implementation details.',
  'Interview follow-up':
      'Ask me one realistic interview follow-up. Do not answer it yet.',
};

class _MentorSheet extends ConsumerStatefulWidget {
  const _MentorSheet({required this.quest});
  final SideQuest quest;

  @override
  ConsumerState<_MentorSheet> createState() => _MentorSheetState();
}

class _MentorSheetState extends ConsumerState<_MentorSheet> {
  final question = TextEditingController(text: _suggestions.values.first);
  String? error;
  bool loading = false;

  @override
  void dispose() {
    question.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configuration = ref.watch(aiConfigurationProvider);
    final transcript =
        ref.watch(mentorTranscriptProvider(widget.quest.id)).valueOrNull ??
        const [];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ask ${configuration.provider.label}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            '${configuration.model.label} for context-aware SideQuest help.',
            style: TextStyle(color: Palette.white(.58)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: label, value: prompt)
                  in _suggestions.entries)
                ActionChip(
                  label: Text(label),
                  onPressed: () => setState(() {
                    question.text = prompt;
                    error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: question,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Why Kafka instead of Redis?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: loading ? null : _ask,
            child: Text(loading ? 'Thinking...' : 'Ask'),
          ),
          if (transcript.isNotEmpty) const SizedBox(height: 16),
          for (final message in transcript)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                message.content,
                style: TextStyle(
                  height: 1.4,
                  color: switch (message.role) {
                    MentorRole.assistant => Colors.white,
                    MentorRole.user => Palette.white(.55),
                  },
                ),
              ),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(error!, style: const TextStyle(color: Palette.pink)),
            ),
        ],
      ),
    );
  }

  Future<void> _ask() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await ref
          .read(mentorProvider)
          .ask(
            widget.quest,
            question.text.trim(),
            ref.read(aiConfigurationProvider),
          );
    } on AiException catch (exception) {
      error = exception.message;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}
