import '../content/side_quest.dart';

/// One try at a quest: the order its choices are in and how far it got.
class QuestAttempt {
  const QuestAttempt({
    required this.options,
    this.choice,
    this.isAnswered = false,
    this.counts = true,
  });

  QuestAttempt.practice(SideQuest quest, DateTime now)
    : this(
        options: quest.optionsInOrder(now.millisecondsSinceEpoch),
        counts: false,
      );

  /// In the order they are shown.
  final List<QuestOption> options;
  final QuestOption? choice;
  final bool isAnswered;

  /// False when the quest was answered already and is not due again.
  final bool counts;

  QuestAttempt choose(QuestOption choice) =>
      QuestAttempt(options: options, choice: choice, counts: counts);

  QuestAttempt answer() => QuestAttempt(
    options: options,
    choice: choice,
    isAnswered: true,
    counts: counts,
  );
}
