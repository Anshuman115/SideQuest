import 'dart:math';

import '../content/concept.dart';
import '../content/quest.dart';
import 'day.dart';

class Answer {
  const Answer({
    required this.sceneId,
    required this.choiceId,
    required this.verdict,
    required this.day,
  });

  final String sceneId;
  final String choiceId;
  final Verdict verdict;
  final Day day;
}

/// How well someone knows an idea.
enum Strength {
  learning('Learning', 'Right on one day at most, or missed last time.'),
  comfortable('Comfortable', 'Right on two days, and right last time.'),
  strong(
    'Strong',
    'Right in two different stories, and still right after a week or more. '
        'It means strong in the stories you have seen.',
  );

  const Strength(this.label, this.meaning);
  final String label;
  final String meaning;
}

/// Days until an idea comes back, after each right answer in a row.
const reviewWaits = [1, 3, 7, 21, 60];

/// A right answer after this many days shows more than memory.
const longWait = 7;

class ConceptProgress {
  const ConceptProgress({
    required this.strength,
    required this.due,
    required this.wait,
    required this.rightDays,
  });

  final Strength strength;
  final Day due;

  /// Days between the last counted answer and [due].
  final int wait;
  final int rightDays;
}

/// Everything the app knows about what someone learned, worked out from their
/// answers.
class LearningRecord {
  LearningRecord({
    required List<Quest> quests,
    required this.answers,
    required this.today,
  }) {
    final conceptOf = {
      for (final quest in quests)
        for (final scene in quest.stories) scene.id: quest.concept,
    };
    final byConcept = <Concept, List<Answer>>{};
    for (final answer in answers) {
      _latest[answer.sceneId] = answer;
      if (conceptOf[answer.sceneId] case final concept?) {
        byConcept.putIfAbsent(concept, () => []).add(answer);
      }
    }
    byConcept.forEach((concept, answers) {
      _progress[concept] = _progressFrom(answers, today);
    });
  }

  /// Oldest first.
  final List<Answer> answers;
  final Day today;
  final _latest = <String, Answer>{};
  final _progress = <Concept, ConceptProgress>{};

  Answer? latest(String sceneId) => _latest[sceneId];
  ConceptProgress? progress(Concept concept) => _progress[concept];
  Iterable<Concept> get concepts => _progress.keys;

  bool isDue(Concept concept) {
    final progress = _progress[concept];
    return progress != null && progress.due <= today;
  }

  /// Whether a story answered on an earlier day should ask again.
  bool asksAgain(Lesson lesson) {
    final last = latest(lesson.scene.id);
    return last != null && last.day != today && isDue(lesson.quest.concept);
  }

  int timesAnswered(String sceneId) =>
      answers.where((answer) => answer.sceneId == sceneId).length;
}

ConceptProgress _progressFrom(List<Answer> answers, Day today) {
  var step = 0;
  Day? due;
  var waited = 0;
  var lastWasRight = false;
  final rightDays = <Day>{};
  final rightScenes = <String>{};
  final seen = <(String, Day)>{};

  for (final answer in answers) {
    // The clock may have been set back since.
    final day = today < answer.day ? today : answer.day;
    if (!seen.add((answer.sceneId, day))) continue;
    final isRight = answer.verdict == Verdict.fits;
    final isEarly = due != null && day < due;
    if (isEarly && answer.verdict != Verdict.breaks) continue;

    waited = due == null ? 0 : reviewWaits[step];
    step = switch (answer.verdict) {
      Verdict.fits => due == null ? 0 : min(step + 1, reviewWaits.length - 1),
      Verdict.costs => step,
      Verdict.breaks => 0,
    };
    due = day + reviewWaits[step];
    lastWasRight = isRight;
    if (isRight) {
      rightDays.add(day);
      rightScenes.add(answer.sceneId);
    }
  }

  final isComfortable = lastWasRight && rightDays.length > 1;
  return ConceptProgress(
    strength: !isComfortable
        ? Strength.learning
        : rightScenes.length > 1 && waited >= longWait
        ? Strength.strong
        : Strength.comfortable,
    due: due!,
    wait: reviewWaits[step],
    rightDays: rightDays.length,
  );
}
