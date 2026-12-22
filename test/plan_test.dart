import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/progress/day.dart';
import 'package:sidequest/progress/learning_record.dart';
import 'package:sidequest/today/plan.dart';

/// Answers whatever Today shows, day after day, always right.
class _Learner {
  final answers = <Answer>[];
  var today = const Day(100);

  LearningRecord get record =>
      LearningRecord(quests: quests, answers: answers, today: today);

  Lesson? next({bool more = false}) => nextLesson(quests, record, more: more);

  void answer(Lesson lesson, [Verdict verdict = Verdict.fits]) => answers.add(
    Answer(
      sceneId: lesson.scene.id,
      choiceId: 'any',
      verdict: verdict,
      day: today,
    ),
  );

  List<Lesson> finishDay() {
    final lessons = <Lesson>[];
    for (var lesson = next(); lesson != null; lesson = next()) {
      answer(lesson);
      lessons.add(lesson);
    }
    today += 1;
    return lessons;
  }
}

void main() {
  test('the first launch opens the payment quest, then two more', () {
    final day = _Learner().finishDay();
    expect(day, hasLength(3));
    expect(day.first.quest.id, 'upi-double-tap');
    expect(day.map((lesson) => lesson.quest.domain).toSet(), hasLength(3));
  });

  test('later days mix at most two reviews with something new', () {
    final learner = _Learner()..finishDay();
    for (var i = 0; i < 10; i++) {
      final day = learner.finishDay();
      expect(day, hasLength(3));
      expect(day.where((lesson) => lesson.isReview).length, lessThan(3));
    }
  });

  test('reviews use a new story, and keep one for the first long wait', () {
    final learner = _Learner();
    final first = learner.next()!;
    learner.answer(first);
    Lesson review() =>
        reviewLesson(first.quest.concept, quests, learner.record);

    learner.today += 1;
    final second = review();
    expect(second.scene.id, isNot(first.scene.id));
    learner.answer(second);

    learner.today += 3;
    expect(review().scene.id, first.scene.id);
    learner.answer(review());

    learner.today += 7;
    expect({
      first.scene.id,
      second.scene.id,
    }, isNot(contains(review().scene.id)));
  });

  test('one more goes past the daily three', () {
    final learner = _Learner();
    for (var i = 0; i < 3; i++) {
      learner.answer(learner.next()!);
    }
    expect(learner.next(), isNull);
    expect(learner.next(more: true), isNotNull);
  });

  test('an answer about a removed quest does not break the plan', () {
    final learner = _Learner()
      ..answers.add(
        const Answer(
          sceneId: 'gone',
          choiceId: 'any',
          verdict: Verdict.fits,
          day: Day(99),
        ),
      );
    expect(learner.next(), isNotNull);
  });

  test('nothing is left once every idea is met and none is due', () {
    final learner = _Learner();
    for (final quest in quests) {
      learner.answer(Lesson(quest, quest.scene));
    }
    expect(learner.next(more: true), isNull);
    expect(nextReviewDay(learner.record), learner.today + 1);
  });
}
