import 'dart:math';

import 'concept.dart';
import 'picture.dart';

enum Domain {
  payments('Payments'),
  data('Data'),
  caching('Caching'),
  queues('Queues and events'),
  reliability('Reliability'),
  networking('Networking'),
  releases('Releases'),
  security('Security'),
  realTime('Real time');

  const Domain(this.label);
  final String label;
}

/// How a choice turns out in its story. The names are stored with each answer,
/// so they must never change.
enum Verdict {
  fits('Best fit'),
  costs('Works, at a cost'),
  breaks('Breaks');

  const Verdict(this.label);
  final String label;
}

class Quest {
  const Quest({
    required this.title,
    required this.domain,
    required this.level,
    required this.concept,
    this.related = const [],
    required this.scene,
    required this.takeaway,
    required this.limit,
    required this.alternative,
    required this.why,
    required this.twist,
    required this.reviews,
    this.sources = const [],
  });

  final String title;
  final Domain domain;

  /// 1 needs no special knowledge, 2 needs one idea, 3 combines two.
  final int level;

  /// The one idea an answer is evidence for.
  final Concept concept;
  final List<Concept> related;

  final Scene scene;
  final String takeaway;

  /// Where the best fit stops working.
  final String limit;

  /// When another choice would be better.
  final String alternative;
  final List<Explanation> why;

  /// The same problem made harder.
  final Scene twist;

  /// Other stories about [concept], used when it comes back.
  final List<Scene> reviews;

  /// Empty when the quest is a worked example.
  final List<Source> sources;

  /// Stored on phones, so it must never change.
  String get id => scene.id;

  /// Every story that asks about [concept]. The harder one is not among them.
  List<Scene> get stories => [scene, ...reviews];
}

/// A situation and one decision about it.
class Scene {
  const Scene({
    required this.id,
    required this.story,
    this.facts = const [],
    required this.question,
    required this.choices,
  });

  final String id;
  final String story;

  /// What the best fit depends on, shown before the decision.
  final List<String> facts;
  final String question;
  final List<Choice> choices;

  Choice get best =>
      choices.firstWhere((choice) => choice.verdict == Verdict.fits);

  Choice? choice(String? id) =>
      choices.where((choice) => choice.id == id).firstOrNull;

  /// The same [attempt] always gives the same order.
  List<Choice> inOrder(int attempt) {
    final seed = id.codeUnits.fold(
      attempt,
      (hash, unit) => (hash * 31 + unit) & 0x3fffffff,
    );
    return [...choices]..shuffle(Random(seed));
  }
}

/// One decision to make: a quest, or another story about its concept.
class Lesson {
  const Lesson(this.quest, this.scene);
  final Quest quest;
  final Scene scene;

  bool get isReview => scene != quest.scene;
}

class Choice {
  const Choice(
    this.id,
    this.text, {
    required this.verdict,
    required this.result,
    required this.because,
    this.onlyIf,
    this.picture,
  });

  final String id;
  final String text;
  final Verdict verdict;

  /// What happens, in a few words: "Two charges. ₹2,400 taken."
  final String result;
  final String because;

  /// The condition for [result], when the story does not settle it. Reads
  /// after "Happens if": "both taps arrive together".
  final String? onlyIf;
  final Picture? picture;
}

class Explanation {
  const Explanation(this.question, this.answer);
  final String question;
  final String answer;
}

class Source {
  const Source(this.title, this.url);
  final String title;
  final String url;
}
