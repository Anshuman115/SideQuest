import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/catalog.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/progress/day.dart';
import 'package:sidequest/progress/learning_record.dart';

final _quest = quests.first;
final _stories = [_quest.scene, ..._quest.reviews];

/// Answers given as (day, story, verdict).
ConceptProgress _after(List<(int, int, Verdict)> answers, {int today = 500}) =>
    LearningRecord(
      quests: quests,
      today: Day(today),
      answers: [
        for (final (day, story, verdict) in answers)
          Answer(
            sceneId: _stories[story].id,
            choiceId: 'any',
            verdict: verdict,
            day: Day(day),
          ),
      ],
    ).progress(_quest.concept)!;

void main() {
  const fits = Verdict.fits, costs = Verdict.costs, breaks = Verdict.breaks;

  test('right answers on their due days wait 1, 3, 7, 21 and 60 days', () {
    final answers = <(int, int, Verdict)>[];
    var day = 100;
    for (final wait in [1, 3, 7, 21, 60, 60]) {
      answers.add((day, 0, fits));
      expect(_after(answers).due.number, day + wait);
      day += wait;
    }
  });

  test('a wrong answer starts again at one day', () {
    final progress = _after([(1, 0, fits), (2, 0, fits), (5, 0, breaks)]);
    expect(progress.due.number, 6);
    expect(progress.strength, Strength.learning);
  });

  test('a choice that costs too much repeats the same wait', () {
    final progress = _after([(1, 0, fits), (2, 0, fits), (5, 0, costs)]);
    expect(progress.due.number, 8);
  });

  test('a right answer before the due day changes nothing', () {
    final progress = _after([(1, 0, fits), (2, 0, fits), (3, 1, fits)]);
    expect(progress.due.number, 5);
    expect(progress.rightDays, 2);
  });

  test('a wrong answer before the due day counts', () {
    expect(_after([(1, 0, fits), (2, 0, fits), (3, 0, breaks)]).due.number, 4);
  });

  test('only the first answer to a story each day counts', () {
    final progress = _after([(1, 0, breaks), (1, 0, fits)]);
    expect(progress.rightDays, 0);
    expect(progress.due.number, 2);
  });

  test('comfortable needs two right days', () {
    expect(_after([(1, 0, fits)]).strength, Strength.learning);
    expect(_after([(1, 0, fits), (2, 1, fits)]).strength, Strength.comfortable);
  });

  test('strong needs two stories and a wait of a week', () {
    final week = [(1, 0, fits), (2, 0, fits), (5, 0, fits)];
    expect(_after(week).strength, Strength.comfortable);
    expect(_after([...week, (12, 1, fits)]).strength, Strength.strong);
    expect(_after([...week, (12, 0, fits)]).strength, Strength.comfortable);
  });

  test('an answer from a later date than today does not hide an idea', () {
    expect(_after([(900, 0, fits)], today: 10).due.number, 11);
  });

  test('a local date near midnight stays on its own day', () {
    expect(
      Day.of(DateTime(2026, 3, 9, 23, 59)) - Day.of(DateTime(2026, 3, 9)),
      0,
    );
    expect(
      Day.of(DateTime(2026, 3, 10)) - Day.of(DateTime(2026, 3, 9, 23, 59)),
      1,
    );
  });

  test('days are named the way people say them', () {
    final monday = Day.of(DateTime(2026, 3, 9));
    expect((monday + 1).seenFrom(monday), 'tomorrow');
    expect((monday + 3).seenFrom(monday), 'Thursday');
    expect((monday + 7).seenFrom(monday), '16 March');
  });
}
