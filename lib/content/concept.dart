/// One idea from system design, named only after the learner has met it.
class Concept {
  const Concept({
    required this.id,
    required this.name,
    required this.summary,
    required this.how,
    required this.avoid,
  });

  final String id;
  final String name;

  /// One sentence.
  final String summary;
  final String how;

  /// When not to use it, or what it does not do.
  final String avoid;
}
