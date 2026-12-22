enum VerificationStatus {
  engineeringInference,
  publiclyDocumented,
  hypothetical;

  static VerificationStatus fromDb(String value) => switch (value) {
    'PUBLICLY_DOCUMENTED' => VerificationStatus.publiclyDocumented,
    'HYPOTHETICAL_DESIGN' => VerificationStatus.hypothetical,
    _ => VerificationStatus.engineeringInference,
  };

  String get dbValue => switch (this) {
    VerificationStatus.publiclyDocumented => 'PUBLICLY_DOCUMENTED',
    VerificationStatus.hypothetical => 'HYPOTHETICAL_DESIGN',
    VerificationStatus.engineeringInference => 'ENGINEERING_INFERENCE',
  };
}

enum ConceptCategory {
  scalability,
  databases,
  caching,
  messaging,
  distributedSystems,
  reliability,
  networking,
  storage,
  architecture,
  observability,
  security,
  interviewFundamentals;

  static ConceptCategory fromDb(String value) => switch (value) {
    'SCALABILITY' => ConceptCategory.scalability,
    'DATABASES' => ConceptCategory.databases,
    'CACHING' => ConceptCategory.caching,
    'MESSAGING' => ConceptCategory.messaging,
    'DISTRIBUTED_SYSTEMS' => ConceptCategory.distributedSystems,
    'RELIABILITY' => ConceptCategory.reliability,
    'NETWORKING' => ConceptCategory.networking,
    'STORAGE' => ConceptCategory.storage,
    'ARCHITECTURE' => ConceptCategory.architecture,
    'OBSERVABILITY' => ConceptCategory.observability,
    'SECURITY' => ConceptCategory.security,
    _ => ConceptCategory.interviewFundamentals,
  };

  String get dbValue => switch (this) {
    ConceptCategory.scalability => 'SCALABILITY',
    ConceptCategory.databases => 'DATABASES',
    ConceptCategory.caching => 'CACHING',
    ConceptCategory.messaging => 'MESSAGING',
    ConceptCategory.distributedSystems => 'DISTRIBUTED_SYSTEMS',
    ConceptCategory.reliability => 'RELIABILITY',
    ConceptCategory.networking => 'NETWORKING',
    ConceptCategory.storage => 'STORAGE',
    ConceptCategory.architecture => 'ARCHITECTURE',
    ConceptCategory.observability => 'OBSERVABILITY',
    ConceptCategory.security => 'SECURITY',
    ConceptCategory.interviewFundamentals => 'INTERVIEW_FUNDAMENTALS',
  };

  String get label => switch (this) {
    ConceptCategory.scalability => 'Scalability',
    ConceptCategory.databases => 'Databases',
    ConceptCategory.caching => 'Caching',
    ConceptCategory.messaging => 'Messaging',
    ConceptCategory.distributedSystems => 'Distributed systems',
    ConceptCategory.reliability => 'Reliability',
    ConceptCategory.networking => 'Networking',
    ConceptCategory.storage => 'Storage',
    ConceptCategory.architecture => 'Architecture',
    ConceptCategory.observability => 'Observability',
    ConceptCategory.security => 'Security',
    ConceptCategory.interviewFundamentals => 'Interview fundamentals',
  };
}

class Concept {
  const Concept({
    required this.id,
    required this.slug,
    required this.name,
    required this.category,
    required this.definition,
    required this.eli5Definition,
    required this.technicalDefinition,
    required this.whyItExists,
    required this.examples,
    required this.color,
    this.whenNotToUse,
  });
  final String id;
  final String slug;
  final String name;
  final ConceptCategory category;
  final String definition;
  final String eli5Definition;
  final String technicalDefinition;
  final List<String> whyItExists;
  final List<String> examples;
  final String? whenNotToUse;
  final int color;
}

class ConceptRelationship {
  const ConceptRelationship({
    required this.conceptId,
    required this.relatedConceptId,
    required this.relationshipType,
  });
  final String conceptId;
  final String relatedConceptId;
  final String relationshipType;
}

class QuestOption {
  const QuestOption(
    this.label,
    this.isCorrect,
    this.feedback, {
    this.id,
    this.position = 0,
  });
  final String? id;
  final String label;
  final bool isCorrect;
  final String feedback;
  final int position;
}

class SideQuest {
  const SideQuest({
    required this.id,
    required this.slug,
    required this.eyebrow,
    required this.title,
    required this.hook,
    required this.question,
    required this.estimate,
    required this.estimatedSeconds,
    required this.difficulty,
    required this.options,
    required this.answer,
    required this.eli5,
    required this.engineering,
    required this.concepts,
    required this.scaleTwist,
    required this.tradeoff,
    required this.status,
    required this.sources,
    this.interviewFollowup,
  });
  final String id;
  final String slug;
  final String eyebrow;
  final String title;
  final String hook;
  final String question;
  final String estimate;
  final int estimatedSeconds;
  final int difficulty;
  final List<QuestOption> options;
  final String answer;
  final String eli5;
  final String engineering;
  final List<String> concepts;
  final String scaleTwist;
  final String tradeoff;
  final VerificationStatus status;
  final List<String> sources;
  final String? interviewFollowup;
}

class QuestHistoryEntry {
  const QuestHistoryEntry({
    required this.sidequestId,
    required this.firstSeenAt,
    required this.lastOpenedAt,
    required this.reopenCount,
    this.selectedOptionId,
    this.completedAt,
  });
  final String sidequestId;
  final String? selectedOptionId;
  final DateTime firstSeenAt;
  final DateTime lastOpenedAt;
  final DateTime? completedAt;
  final int reopenCount;
  bool get isCompleted => completedAt != null;
}
