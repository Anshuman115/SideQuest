import 'dart:math';

import 'concept.dart';

/// What the author says the quest rests on. It does not mean anyone checked.
enum VerificationStatus {
  engineeringInference,
  publiclyDocumented,
  hypothetical,
}

  const VerificationStatus(this.label);
  final String label;
  final String note;
}

class QuestOption {
  const QuestOption({
    required this.id,
    required this.label,
    required this.feedback,
    this.isCorrect = false,
  });

  /// Chosen answers are stored under this ID, so it must never change.
  final String id;
  final String label;
  final String feedback;
  final bool isCorrect;
}

class Source {
  const Source(this.title, this.url);
  final String title;
  final String url;
}

/// One box in a simplified teaching flow. It explains a valid design without
/// claiming to reproduce a company's private architecture.
class ArchitectureStep {
  const ArchitectureStep(this.name, this.role);
  final String name;
  final String role;
}

class SideQuest {
  const SideQuest({
    required this.id,
    required this.topic,
    required this.minutes,
    required this.title,
    required this.hook,
    required this.question,
    required this.options,
    required this.answer,
    required this.eli5,
    required this.engineering,
    required this.architecture,
    required this.concepts,
    required this.scaleTwist,
    required this.tradeoff,
    required this.interviewFollowup,
    required this.status,
    required this.sources,
    this.state = PublicationState.needsReview,
    this.problem,
  });

  /// History, bookmarks and transcripts are stored under this ID, so it must
  /// never change.
  final String id;
  final String topic;
  final int minutes;
  final String title;

  /// Reads like a production incident. The first line stands alone in lists.
  final String hook;
  final String question;
  final List<QuestOption> options;
  final String answer;
  final String eli5;
  final String engineering;
  final List<ArchitectureStep> architecture;

  /// Most important first. The feed shows only the first one.
  final List<Concept> concepts;
  final String scaleTwist;
  final String tradeoff;
  final String interviewFollowup;
  final VerificationStatus status;
  final List<Source> sources;
  final PublicationState state;

  /// What is wrong with a quarantined quest, in words its readers see.
  final String? problem;

  bool get isQuarantined => state == PublicationState.quarantined;

  /// The same [attempt] always gives the same order.
  List<QuestOption> optionsInOrder(int attempt) {
    final seed = id.codeUnits.fold(
      attempt,
      (hash, unit) => (hash * 31 + unit) & 0x3fffffff,
    );
    return [...options]..shuffle(Random(seed));
  }

  String get estimate => '$minutes min';
  String get eyebrow => '$topic · $minutes MIN';
  String get lead => hook.split('\n').first;

  List<String> get referenceTools =>
      {for (final concept in concepts) ...concept.tools}.take(4).toList();
}
