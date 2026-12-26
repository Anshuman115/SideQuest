import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_configuration.dart';
import '../content/quest.dart';
import '../settings/ai_settings_screen.dart';
import '../ui/cover.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import 'mentor.dart';

/// Opens questions about [lesson]. [answer] is null when the learner did not
/// know.
Future<void> openMentor(BuildContext context, Lesson lesson, Choice? answer) =>
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => MentorScreen(lesson, answer)));

class MentorScreen extends ConsumerStatefulWidget {
  const MentorScreen(this.lesson, this.answer, {super.key});
  final Lesson lesson;
  final Choice? answer;

  @override
  ConsumerState<MentorScreen> createState() => _MentorScreenState();
}

class _MentorScreenState extends ConsumerState<MentorScreen> {
  static const _longestQuestion = 1000;
  late final _open = openQuestionProvider(widget.lesson.quest.id);
  final _question = TextEditingController();

  @override
  void initState() {
    super.initState();
    _question.text = ref.read(_open).text ?? '';
  }

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _ask(AiConfiguration configuration) => ref
      .read(_open.notifier)
      .ask(widget.lesson, widget.answer, _question.text.trim(), configuration);

  @override
  Widget build(BuildContext context) {
    final configuration = ref.watch(aiConfigurationProvider).valueOrNull;
    final messages =
        ref
            .watch(mentorTranscriptProvider(widget.lesson.quest.id))
            .valueOrNull ??
        const [];
    final isReady = configuration?.isReady ?? false;
    ref.listen(_open, (_, open) {
      if (open.text == null) _question.clear();
    });
    return CoverTheme(
      domain: widget.lesson.quest.domain,
      child: WritingPage(
        appBar: AppBar(titleSpacing: 0, title: const Text('Ask about this')),
        body: Column(
          children: [
            Expanded(
              child: ReadingWidth(
                // The newest message stays at the bottom.
                child: ListView(
                  reverse: messages.isNotEmpty,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  children: [
                    for (final message in messages.reversed) _Message(message),
                    if (messages.isEmpty && configuration != null)
                      Text(
                        isReady
                            ? 'Ask what you still wonder about: a case the story '
                                  'leaves out, or why your choice failed.'
                            : 'This needs an AI provider of your own, such as '
                                  'Gemini or OpenAI. The rest of the app works '
                                  'without it.',
                        style: context.text.bodyLarge,
                      ),
                  ],
                ),
              ),
            ),
            if (configuration != null && isReady)
              _input(configuration, ref.watch(_open)),
          ],
        ),
        bottom: configuration == null || isReady
            ? null
            : ActionBar(
                label: 'Set up AI',
                onPressed: () => openAiSettings(context),
              ),
      ),
    );
  }

  Widget _input(AiConfiguration configuration, OpenQuestion open) {
    // A phone on its side has room for one line above the keyboard.
    final isTight =
        context.isShort && MediaQuery.viewInsetsOf(context).bottom > 0;
    return DecoratedBox(
      decoration: BoxDecoration(color: context.colors.bar),
      child: SafeArea(
        top: false,
        child: ReadingWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _question,
                    enabled: !open.isWaiting,
                    minLines: 1,
                    maxLines: isTight ? 1 : 4,
                    maxLength: _longestQuestion,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Your question',
                      counterText: '',
                      errorText: isTight ? null : open.error,
                    ),
                  ),
                ),
                if (open.isWaiting)
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: 'Waiting for a reply',
                      ),
                    ),
                  )
                else
                  IconButton(
                    tooltip: 'Send',
                    padding: const EdgeInsets.all(14),
                    icon: const Icon(Icons.send_outlined),
                    onPressed: _question.text.trim().isEmpty
                        ? null
                        : () => _ask(configuration),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);
  final MentorMessage message;

  @override
  Widget build(BuildContext context) {
    final isOwn = message.role == MentorRole.user;
    final scheme = Theme.of(context).colorScheme;
    const round = Radius.circular(16);
    return Padding(
      padding: EdgeInsets.fromLTRB(isOwn ? 40 : 0, 16, isOwn ? 0 : 24, 0),
      child: Column(
        crossAxisAlignment: isOwn
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(isOwn ? 'You' : 'AI', style: context.text.bodySmall),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isOwn ? scheme.primary : context.colors.card,
              borderRadius: BorderRadius.only(
                topLeft: isOwn ? round : const Radius.circular(4),
                topRight: isOwn ? const Radius.circular(4) : round,
                bottomLeft: round,
                bottomRight: round,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SelectableText(
                message.content,
                style: context.text.bodyLarge!.copyWith(
                  color: isOwn ? scheme.onPrimary : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
