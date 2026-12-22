enum ConceptCategory {
  scalability('Scalability'),
  databases('Databases'),
  caching('Caching'),
  messaging('Messaging'),
  distributedSystems('Distributed systems'),
  reliability('Reliability'),
  networking('Networking'),
  storage('Storage'),
  architecture('Architecture'),
  observability('Observability'),
  security('Security'),
  interviewFundamentals('Interview fundamentals');

  const ConceptCategory(this.label);
  final String label;
}

class Concept {
  const Concept({
    required this.id,
    required this.name,
    required this.category,
    required this.definition,
    required this.eli5Definition,
    required this.technicalDefinition,
    required this.whyItExists,
    required this.examples,
    required this.whenNotToUse,
    required this.color,
    this.tools = const [],
  });

  /// Learning progress is stored under this ID, so it must never change.
  final String id;
  final String name;
  final ConceptCategory category;
  final String definition;
  final String eli5Definition;
  final String technicalDefinition;
  final List<String> whyItExists;
  final List<String> examples;
  final String whenNotToUse;
  final int color;

  /// Real products that implement the idea.
  final List<String> tools;
}
