import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_client.dart';
import '../ai/ai_configuration.dart';
import '../ai/ai_protocol.dart';
import '../ai/ai_settings_screen.dart';
import '../ui/palette.dart';
import '../ui/widgets.dart';
import 'interview_answer_card.dart';
import 'interview_repository.dart';
import 'interview_review.dart';
import 'interview_steps.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  InterviewSession? session;

  @override
  Widget build(BuildContext context) => switch (session) {
    null => _SessionPicker(
      onPick: (picked) => setState(() => session = picked),
    ),
    final session => _SessionPage(session: session),
  };
}

class _SessionPicker extends ConsumerWidget {
  const _SessionPicker({required this.onPick});
  final ValueChanged<InterviewSession> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions =
        ref.watch(interviewSessionsProvider).valueOrNull ?? const [];
    const heading = TextStyle(fontSize: 19, fontWeight: FontWeight.w800);
    return Scaffold(
      appBar: AppBar(title: const Text('Interview Brain')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Interview Brain',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Text(
            'A guided system-design practice session with optional review.',
            style: TextStyle(color: Palette.white(.62)),
          ),
          const SizedBox(height: 24),
          const Text('Choose a prompt', style: heading),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final topic in interviewTopics)
                ActionChip(
                  label: Text(topic.replaceFirst('Design ', '')),
                  onPressed: () async {
                    final started = await ref
                        .read(interviewRepositoryProvider)
                        .start(topic);
                    if (context.mounted) onPick(started);
                  },
                ),
            ],
          ),
          if (sessions.isNotEmpty) ...[
            const SizedBox(height: 28),
            const Text('Continue a session', style: heading),
          ],
          for (final session in sessions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(session.topic),
              subtitle: Text(
                'Updated ${MaterialLocalizations.of(context).formatShortDate(session.updatedAt.toLocal())}',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => onPick(session),
            ),
        ],
      ),
    );
  }
}

class _SessionPage extends ConsumerStatefulWidget {
  const _SessionPage({required this.session});
  final InterviewSession session;

  @override
  ConsumerState<_SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends ConsumerState<_SessionPage> {
  final draft = TextEditingController();
  final reviewingSteps = <int>{};
  final reviewErrors = <int, String>{};
  bool saving = false;
  String? inputError;

  String get sessionId => widget.session.id;

  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configuration = ref.watch(aiConfigurationProvider);
    final answers =
        ref.watch(interviewAnswersProvider(sessionId)).valueOrNull ?? const [];
    final reviews =
        ref.watch(interviewReviewsProvider(sessionId)).valueOrNull ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(widget.session.topic)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Interview Brain',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'Write your reasoning. ${configuration.model.label} on '
            '${configuration.provider.label} reviews each saved answer against an '
            'interview rubric.',
            style: TextStyle(color: Palette.white(.62)),
          ),
          const SizedBox(height: 12),
          _Progress(completed: answers.length),
          const SizedBox(height: 12),
          _ProviderStatus(configuration: configuration),
          const SizedBox(height: 20),
          for (final answer in answers)
            InterviewAnswerCard(
              step: interviewSteps[answer.step],
              answer: answer.content,
              review: reviews[answer.step],
              reviewing: reviewingSteps.contains(answer.step),
              reviewError: reviewErrors[answer.step],
              provider: configuration.provider,
              onReview: () => _review(answer, answers),
            ),
          if (answers.length < interviewSteps.length)
            ..._nextStep(configuration, answers)
          else
            _Finished(reviewed: reviews.length),
        ],
      ),
    );
  }

  List<Widget> _nextStep(
    AiConfiguration configuration,
    List<InterviewAnswer> answers,
  ) {
    final step = interviewSteps[answers.length];
    return [
      AccentPanel(
        label: '${answers.length + 1}. ${step.label}'.toUpperCase(),
        accent: Palette.lime,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              step.prompt,
              style: const TextStyle(fontSize: 17, height: 1.35),
            ),
            const SizedBox(height: 8),
            Text(
              'Use the outline below or start from scratch.',
              style: TextStyle(fontSize: 13, color: Palette.white(.5)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: draft,
        minLines: 7,
        maxLines: 14,
        maxLength: 6000,
        decoration: InputDecoration(
          hintText: step.starter,
          hintStyle: TextStyle(color: Palette.white(.62)),
          border: const OutlineInputBorder(),
        ),
      ),
      if (inputError != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(inputError!, style: const TextStyle(color: Palette.pink)),
        ),
      FilledButton.icon(
        onPressed: saving ? null : () => _save(answers),
        icon: saving
            ? const ButtonSpinner()
            : const Icon(Icons.rate_review_outlined),
        label: Text(
          saving
              ? 'Saving...'
              : configuration.hasKey
              ? 'Save and review with ${configuration.provider.label}'
              : 'Save without AI review',
        ),
      ),
    ];
  }

  Future<void> _save(List<InterviewAnswer> earlier) async {
    final answer = InterviewAnswer(earlier.length, draft.text.trim());
    if (answer.content.isEmpty) {
      setState(() => inputError = 'Write your reasoning before continuing.');
      return;
    }
    setState(() {
      saving = true;
      inputError = null;
    });
    try {
      await ref.read(interviewRepositoryProvider).saveAnswer(sessionId, answer);
      draft.clear();
    } on Exception {
      if (mounted) {
        setState(() => inputError = 'Could not save this answer. Try again.');
      }
      return;
    } finally {
      if (mounted) setState(() => saving = false);
    }
    if (mounted) await _review(answer, earlier);
  }

  Future<void> _review(
    InterviewAnswer answer,
    List<InterviewAnswer> answers,
  ) async {
    final step = answer.step;
    final configuration = ref.read(aiConfigurationProvider);
    if (!configuration.hasKey) {
      setState(
        () => reviewErrors[step] =
            'Unreviewed. Add a ${configuration.provider.label} key in AI Settings.',
      );
      return;
    }
    setState(() {
      reviewingSteps.add(step);
      reviewErrors.remove(step);
    });
    final repository = ref.read(interviewRepositoryProvider);
    try {
      final review = await reviewInterviewAnswer(
        ref.read(aiClientProvider),
        configuration,
        topic: widget.session.topic,
        step: interviewSteps[step],
        answer: answer.content,
        previousAnswers: [
          for (final earlier in answers)
            if (earlier.step < step) earlier.content,
        ],
      );
      await repository.saveReview(sessionId, step, review);
    } on AiException catch (error) {
      reviewErrors[step] = error.message;
    } on Exception {
      reviewErrors[step] = 'The review could not be saved. Please retry.';
    } finally {
      if (mounted) setState(() => reviewingSteps.remove(step));
    }
  }
}

class _ProviderStatus extends StatelessWidget {
  const _ProviderStatus({required this.configuration});
  final AiConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final ready = configuration.hasKey;
    final color = ready ? Palette.lime : Palette.pink;
    return Panel(
      padding: 12,
      radius: 12,
      borderColor: color.withValues(alpha: .35),
      child: Row(
        children: [
          Icon(
            ready ? Icons.verified_user : Icons.key_off,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${configuration.provider.label} · ${configuration.model.label}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ready
                      ? 'Ready to review your answers.'
                      : 'Add a key for feedback. Your answers will still be saved.',
                  style: TextStyle(fontSize: 12, color: Palette.white(.62)),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AiSettingsScreen())),
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.completed});
  final int completed;

  @override
  Widget build(BuildContext context) => Panel(
    padding: 14,
    radius: 14,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Progress',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text('$completed of ${interviewSteps.length}'),
          ],
        ),
        const SizedBox(height: 9),
        LinearProgressIndicator(value: completed / interviewSteps.length),
      ],
    ),
  );
}

class _Finished extends StatelessWidget {
  const _Finished({required this.reviewed});
  final int reviewed;

  @override
  Widget build(BuildContext context) => Panel(
    padding: 22,
    radius: 18,
    color: Palette.limeSurface,
    child: Column(
      children: [
        const Icon(Icons.auto_awesome, color: Palette.lime),
        const SizedBox(height: 10),
        const Text(
          'Interview rehearsal complete.',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(
          '$reviewed of ${interviewSteps.length} answers have persisted AI feedback. Unreviewed answers can be retried above.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
