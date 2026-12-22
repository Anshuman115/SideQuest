import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/local/database.dart';
import '../../domain/ai_models.dart';
import '../../services/ai_provider_client.dart';
import '../settings/settings_screen.dart';

class _InterviewStep {
  const _InterviewStep(this.label, this.prompt, this.starter, this.checkpoints);

  final String label;
  final String prompt;
  final String starter;
  final List<String> checkpoints;
}

const _steps = <_InterviewStep>[
  _InterviewStep(
    'Requirements',
    'What must the system do? What is explicitly out of scope?',
    'Core flows:\n- ...\n\nOut of scope:\n- ...\n\nQuality targets:\n- ...',
    [
      'Core user flows and explicit exclusions',
      'Correctness or safety invariants',
      'Latency, availability, and durability expectations',
      'One clarifying question that changes the design',
    ],
  ),
  _InterviewStep(
    'Scale',
    'Estimate users, requests per second, storage growth, and latency targets.',
    'Assumptions:\n- Daily users: ...\n- Busy-minute requests: ...\n- Request size: ...\n- Data kept for: ...',
    [
      'Daily and concurrent active users',
      'Average and peak read/write throughput',
      'Payload size, retention, and storage growth',
      'A stated peak factor and capacity headroom',
    ],
  ),
  _InterviewStep(
    'APIs',
    'What are the two or three most important API calls?',
    'POST /...\nRequest: ...\nResponse: ...\nErrors and idempotency: ...',
    [
      'Request and response contracts',
      'Authentication, authorization, and abuse limits',
      'Idempotency, pagination, and error behavior',
      'Versioning or client compatibility',
    ],
  ),
  _InterviewStep(
    'Data model',
    'What entities exist and what needs durable storage?',
    'Entity: ...\nPrimary key: ...\nImportant indexes: ...\nRetention: ...',
    [
      'Entities, primary keys, and access patterns',
      'Indexes and partition keys driven by those reads',
      'Source of truth and required consistency',
      'Retention, deletion, and lifecycle rules',
    ],
  ),
  _InterviewStep(
    'High-level design',
    'Draw or describe the main request path and service boundaries.',
    'Client -> ... -> ... -> Storage\n\nAsync path: ...\nSource of truth: ...',
    [
      'End-to-end read and write paths',
      'Clear service and data ownership',
      'Synchronous versus asynchronous boundaries',
      'Caches, queues, and potential single points of failure',
    ],
  ),
  _InterviewStep(
    'Deep dive',
    'Which component is most likely to become the bottleneck?',
    'Likely bottleneck: ...\nWhy: ...\nWhat I would change: ...\nMetric to watch: ...',
    [
      'A bottleneck justified by the scale estimate',
      'Partitioning, batching, or caching strategy',
      'Backpressure and overload behavior',
      'Metrics that prove whether the design works',
    ],
  ),
  _InterviewStep(
    'Failure scenarios',
    'What happens when a dependency, region, or database node fails?',
    'Failure: ...\nDetection: ...\nUser impact: ...\nRecovery: ...',
    [
      'Timeouts, bounded retries, and idempotency',
      'Failover and data recovery behavior',
      'Partial failure and ambiguous outcome handling',
      'A safe degraded mode and an alerting signal',
    ],
  ),
  _InterviewStep(
    'Trade-offs',
    'What did you optimise for and what did you deliberately give up?',
    'Decision: ...\nOptimises for: ...\nCosts: ...\nAlternative rejected: ...',
    [
      'The requirement that drove the decision',
      'At least one credible alternative',
      'Latency, consistency, availability, and cost impact',
      'How the design can evolve at ten times the scale',
    ],
  ),
];

const _topics = [
  'Design WhatsApp',
  'Design Instagram Feed',
  'Design Uber',
  'Design YouTube',
  'Design Dropbox',
  'Design a URL Shortener',
  'Design Google Docs',
  'Design Ticketmaster',
];

class InterviewBrainScreen extends ConsumerStatefulWidget {
  const InterviewBrainScreen({super.key});

  @override
  ConsumerState<InterviewBrainScreen> createState() =>
      _InterviewBrainScreenState();
}

class _InterviewBrainScreenState extends ConsumerState<InterviewBrainScreen> {
  String? sessionId;
  String? topic;
  final controller = TextEditingController();
  final reviewingSteps = <int>{};
  final reviewErrors = <int, String>{};
  bool saving = false;
  String? inputError;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (sessionId == null) {
      return _SessionPicker(onStart: _start, onResume: _resume);
    }
    final repository = ref.watch(interviewRepositoryProvider);
    final configuration = ref.watch(aiConfigurationProvider);
    final model = AiModelCatalog.find(
      configuration.provider,
      configuration.activeModel,
    )!;
    return StreamBuilder<List<InterviewMessageRow>>(
      stream: repository.watchMessages(sessionId!),
      builder: (context, answerSnapshot) {
        final answers = answerSnapshot.data ?? const <InterviewMessageRow>[];
        return StreamBuilder<Map<int, InterviewReview>>(
          stream: repository.watchReviews(sessionId!),
          builder: (context, reviewSnapshot) {
            final reviews =
                reviewSnapshot.data ?? const <int, InterviewReview>{};
            final step = answers.length > _steps.length
                ? _steps.length
                : answers.length;
            return Scaffold(
              appBar: AppBar(title: Text(topic ?? 'Interview Brain')),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Interview Brain',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Write your reasoning. ${model.label} on '
                    '${configuration.provider.label} reviews each saved answer against an '
                    'interview rubric.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .62),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InterviewProgress(
                    completed: answers.length,
                    total: _steps.length,
                  ),
                  const SizedBox(height: 12),
                  _ProviderStatus(configuration: configuration),
                  const SizedBox(height: 20),
                  ...answers.map(
                    (answer) => _AnswerCard(
                      step: answer.step,
                      answer: answer.content,
                      review: reviews[answer.step],
                      reviewing: reviewingSteps.contains(answer.step),
                      reviewError: reviewErrors[answer.step],
                      provider: configuration.provider,
                      onReview: () => _review(
                        step: answer.step,
                        answer: answer.content,
                        answers: answers,
                      ),
                    ),
                  ),
                  if (step < _steps.length) ...[
                    _Prompt(step: step),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      minLines: 7,
                      maxLines: 14,
                      maxLength: 6000,
                      decoration: InputDecoration(
                        hintText: _steps[step].starter,
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: .3),
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    if (inputError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          inputError!,
                          style: const TextStyle(color: Color(0xFFFF8FAB)),
                        ),
                      ),
                    FilledButton.icon(
                      onPressed: saving ? null : () => _save(step, answers),
                      icon: saving
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.rate_review_outlined),
                      label: Text(
                        saving
                            ? 'Saving...'
                            : configuration.hasActiveKey
                            ? 'Save and review with ${configuration.provider.label}'
                            : 'Save without AI review',
                      ),
                    ),
                  ] else
                    _Finished(reviewed: reviews.length, total: answers.length),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _start(String value) async {
    final id = await ref.read(interviewRepositoryProvider).start(value);
    if (!mounted) return;
    setState(() {
      sessionId = id;
      topic = value;
    });
  }

  void _resume(InterviewSessionRow session) => setState(() {
    sessionId = session.id;
    topic = session.topic;
  });

  Future<void> _save(int step, List<InterviewMessageRow> answers) async {
    final text = controller.text.trim();
    if (text.isEmpty) {
      setState(() => inputError = 'Write your reasoning before continuing.');
      return;
    }
    setState(() {
      saving = true;
      inputError = null;
    });
    try {
      await ref
          .read(interviewRepositoryProvider)
          .saveAnswer(sessionId: sessionId!, step: step, content: text);
      controller.clear();
    } on Exception {
      if (mounted) {
        setState(() => inputError = 'Could not save this answer. Try again.');
      }
      return;
    } finally {
      if (mounted) setState(() => saving = false);
    }
    if (!mounted) return;
    await _review(step: step, answer: text, answers: answers);
  }

  Future<void> _review({
    required int step,
    required String answer,
    required List<InterviewMessageRow> answers,
  }) async {
    if (reviewingSteps.contains(step)) return;
    final configuration = ref.read(aiConfigurationProvider);
    if (!configuration.hasActiveKey) {
      setState(() {
        reviewErrors[step] =
            'Unreviewed. Add a ${configuration.provider.label} key in AI Settings.';
      });
      return;
    }
    setState(() {
      reviewingSteps.add(step);
      reviewErrors.remove(step);
    });
    try {
      final review = await ref
          .read(aiMentorServiceProvider)
          .reviewInterviewAnswer(
            topic: topic!,
            stepLabel: _steps[step].label,
            prompt: _steps[step].prompt,
            checkpoints: _steps[step].checkpoints,
            answer: answer,
            previousAnswers: answers
                .where((entry) => entry.step < step)
                .map((entry) => entry.content)
                .toList(),
            configuration: configuration,
          );
      await ref
          .read(interviewRepositoryProvider)
          .saveReview(sessionId: sessionId!, step: step, review: review);
    } on AiMentorException catch (error) {
      if (mounted) setState(() => reviewErrors[step] = error.message);
    } on Exception {
      if (mounted) {
        setState(
          () => reviewErrors[step] =
              'The review could not be saved. Please retry.',
        );
      }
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
    final model = AiModelCatalog.find(
      configuration.provider,
      configuration.activeModel,
    )!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF191E1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: configuration.hasActiveKey
              ? const Color(0xFFC6F66A).withValues(alpha: .35)
              : const Color(0xFFFF8FAB).withValues(alpha: .35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            configuration.hasActiveKey ? Icons.verified_user : Icons.key_off,
            size: 18,
            color: configuration.hasActiveKey
                ? const Color(0xFFC6F66A)
                : const Color(0xFFFF8FAB),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${configuration.provider.label} · ${model.label}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  configuration.hasActiveKey
                      ? 'Ready to review your answers.'
                      : 'Add a key for feedback. Your answers will still be saved.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: .62),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }
}

class _InterviewProgress extends StatelessWidget {
  const _InterviewProgress({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final value = total == 0
        ? 0.0
        : (completed / total).clamp(0.0, 1.0).toDouble();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF191E1A),
        borderRadius: BorderRadius.circular(14),
      ),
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
              Text('$completed of $total'),
            ],
          ),
          const SizedBox(height: 9),
          LinearProgressIndicator(value: value),
        ],
      ),
    );
  }
}

class _SessionPicker extends ConsumerWidget {
  const _SessionPicker({required this.onStart, required this.onResume});

  final ValueChanged<String> onStart;
  final ValueChanged<InterviewSessionRow> onResume;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(interviewRepositoryProvider).watchSessions();
    return StreamBuilder<List<InterviewSessionRow>>(
      stream: sessions,
      builder: (context, snapshot) => Scaffold(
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
              style: TextStyle(color: Colors.white.withValues(alpha: .62)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Choose a prompt',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _topics
                  .map(
                    (topic) => ActionChip(
                      label: Text(topic.replaceFirst('Design ', '')),
                      onPressed: () => onStart(topic),
                    ),
                  )
                  .toList(),
            ),
            if ((snapshot.data ?? const []).isNotEmpty) ...[
              const SizedBox(height: 28),
              const Text(
                'Continue a session',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              ...snapshot.data!.map(
                (session) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(session.topic),
                  subtitle: Text(
                    'Updated ${MaterialLocalizations.of(context).formatShortDate(session.updatedAt.toLocal())}',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => onResume(session),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(18),
      border: const Border(
        left: BorderSide(color: Color(0xFFC6F66A), width: 3),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${step + 1}. ${_steps[step].label}'.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFFC6F66A),
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _steps[step].prompt,
          style: const TextStyle(fontSize: 17, height: 1.35),
        ),
        const SizedBox(height: 8),
        Text(
          'Use the outline below or start from scratch.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: .5),
          ),
        ),
      ],
    ),
  );
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.step,
    required this.answer,
    required this.review,
    required this.reviewing,
    required this.reviewError,
    required this.provider,
    required this.onReview,
  });

  final int step;
  final String answer;
  final InterviewReview? review;
  final bool reviewing;
  final String? reviewError;
  final AiProvider provider;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: const Color(0xFF191E1A),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _steps[step].label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: .5),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(answer, style: const TextStyle(height: 1.35)),
        const SizedBox(height: 12),
        if (reviewing)
          const _ReviewLoading()
        else if (review != null)
          _ReviewResult(review: review!, onReviewAgain: onReview)
        else
          _Unreviewed(
            message: reviewError ?? 'This answer has not been reviewed yet.',
            provider: provider,
            onReview: onReview,
          ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              'Manual self-check',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            children: _steps[step].checkpoints
                .map(
                  (checkpoint) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('• $checkpoint'),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    ),
  );
}

class _ReviewLoading extends StatelessWidget {
  const _ReviewLoading();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      SizedBox(width: 10),
      Text('AI is reviewing this answer...'),
    ],
  );
}

class _Unreviewed extends StatelessWidget {
  const _Unreviewed({
    required this.message,
    required this.provider,
    required this.onReview,
  });

  final String message;
  final AiProvider provider;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFF8FAB).withValues(alpha: .08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFF8FAB).withValues(alpha: .25)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'UNREVIEWED',
          style: TextStyle(
            color: Color(0xFFFF8FAB),
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(message),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: onReview,
          child: Text('Review with ${provider.label}'),
        ),
      ],
    ),
  );
}

class _ReviewResult extends StatelessWidget {
  const _ReviewResult({required this.review, required this.onReviewAgain});

  final InterviewReview review;
  final VoidCallback onReviewAgain;

  @override
  Widget build(BuildContext context) {
    final color = review.rating >= 4
        ? const Color(0xFFC6F66A)
        : review.rating == 3
        ? const Color(0xFFFFBF69)
        : const Color(0xFFFF8FAB);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${review.readinessLabel}  ${review.rating}/5',
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                review.provider.label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.summary, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 12),
          _ReviewList(
            label: 'WHAT WORKED',
            values: review.strengths,
            color: const Color(0xFFC6F66A),
          ),
          _ReviewList(
            label: 'MISSING OR TOO SHALLOW',
            values: review.gaps,
            color: const Color(0xFFFFBF69),
          ),
          if (review.incorrectAssumptions.isNotEmpty)
            _ReviewList(
              label: 'INCORRECT ASSUMPTIONS',
              values: review.incorrectAssumptions,
              color: const Color(0xFFFF8FAB),
            ),
          const SizedBox(height: 6),
          const Text(
            'INTERVIEWER FOLLOW-UP',
            style: TextStyle(
              color: Color(0xFF9DD8FF),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 5),
          Text(review.followUp),
          const SizedBox(height: 7),
          Text(
            'Model: ${review.model}',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: .4),
            ),
          ),
          TextButton(
            onPressed: onReviewAgain,
            child: const Text('Review again'),
          ),
        ],
      ),
    );
  }
}

class _ReviewList extends StatelessWidget {
  const _ReviewList({
    required this.label,
    required this.values,
    required this.color,
  });

  final String label;
  final List<String> values;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        ...values.map(
          (value) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('• $value'),
          ),
        ),
      ],
    ),
  );
}

class _Finished extends StatelessWidget {
  const _Finished({required this.reviewed, required this.total});

  final int reviewed;
  final int total;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: const Color(0xFF1D281B),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        const Icon(Icons.auto_awesome, color: Color(0xFFC6F66A)),
        const SizedBox(height: 10),
        const Text(
          'Interview rehearsal complete.',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(
          '$reviewed of $total answers have persisted AI feedback. Unreviewed answers can be retried above.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
