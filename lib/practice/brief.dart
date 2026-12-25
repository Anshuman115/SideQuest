import '../content/quest.dart';

/// The parts of a design, in the order people usually think. The names are
/// stored on phones, so they must never change.
enum Part {
  needs('needs', 'Requirements'),
  numbers('numbers', 'Numbers'),
  design('design', 'Main design'),
  hardPart('hard-part', 'The hard part'),
  failure('failure', 'When it fails');

  const Part(this.id, this.label);
  final String id;
  final String label;
}

/// A product to design, with enough facts to make real decisions.
class Brief {
  const Brief({
    required this.id,
    required this.title,
    required this.look,
    required this.story,
    required this.facts,
    required this.tasks,
  });

  final String id;
  final String title;

  /// The topic whose colors and shapes it borrows.
  final Domain look;
  final String story;

  /// How many people, how much data, and what must never happen.
  final List<String> facts;

  /// One for every [Part].
  final Map<Part, Task> tasks;
}

class Task {
  const Task(this.question, this.points);
  final String question;

  /// What a good answer covers.
  final List<Point> points;
}

class Point {
  const Point(this.text, this.why);

  /// Something an answer either covers or does not.
  final String text;
  final String why;
}
