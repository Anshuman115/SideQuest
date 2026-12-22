import '../content/concept.dart';
import '../content/quest.dart';
import '../progress/day.dart';
import '../progress/learning_record.dart';

const _lessonsPerDay = 3;
const _reviewsPerDay = 2;

/// What to show next. Null when today is finished, or, with [more], when
/// nothing is left at all.
Lesson? nextLesson(
  List<Quest> quests,
  LearningRecord record, {
  bool more = false,
}) {
  final doneToday = {
    for (final answer in record.answers)
      if (answer.day == record.today) answer.sceneId,
  };
  if (!more && doneToday.length >= _lessonsPerDay) return null;

  final reviewsToday = doneToday.where((id) => _wasReview(id, quests, record));
  final review = more || reviewsToday.length < _reviewsPerDay
      ? _nextReview(quests, record)
      : null;
  return review ?? _nextNew(quests, record);
}

/// The first day an idea comes back, or null when none is waiting.
Day? nextReviewDay(LearningRecord record) {
  final days = [
    for (final concept in record.concepts) record.progress(concept)!.due,
  ];
  return days.isEmpty ? null : days.reduce((a, b) => a < b ? a : b);
}

/// Every idea that is due, longest overdue first.
List<Concept> dueConcepts(LearningRecord record) {
  final due = record.concepts.where(record.isDue).toList();
  // Sorting is not stable, so equal days keep the order they were met in.
  final order = {for (final (index, concept) in due.indexed) concept: index};
  return due..sort((a, b) {
    final days = record.progress(a)!.due - record.progress(b)!.due;
    return days != 0 ? days : order[a]! - order[b]!;
  });
}

/// The best story for reviewing [concept] now: one the person has not seen,
/// or the one they saw longest ago. The last unseen story is kept for a long
/// wait, when it shows the most.
Lesson reviewLesson(
  Concept concept,
  List<Quest> quests,
  LearningRecord record,
) {
  final stories = [
    for (final quest in quests)
      if (quest.concept == concept)
        for (final scene in [quest.scene, ...quest.reviews])
          Lesson(quest, scene),
  ];
  final unseen = stories
      .where((story) => record.latest(story.scene.id) == null)
      .toList();
  final isLongWait = record.progress(concept)!.wait >= longWait;
  if (unseen.length > 1 || (unseen.isNotEmpty && isLongWait)) {
    return unseen.first;
  }
  return stories
      .where((story) => record.latest(story.scene.id) != null)
      .reduce(
        (a, b) =>
            record.latest(b.scene.id)!.day < record.latest(a.scene.id)!.day
            ? b
            : a,
      );
}

Lesson? _nextReview(List<Quest> quests, LearningRecord record) {
  final due = dueConcepts(record);
  return due.isEmpty ? null : reviewLesson(due.first, quests, record);
}

Lesson? _nextNew(List<Quest> quests, LearningRecord record) {
  final unmet = quests.where((quest) => record.progress(quest.concept) == null);
  if (unmet.isEmpty) return null;
  final domainOf = {
    for (final quest in quests)
      for (final scene in [quest.scene, ...quest.reviews])
        scene.id: quest.domain,
  };
  final easiest = unmet.map((q) => q.level).reduce((a, b) => a < b ? a : b);
  // The topic met longest ago comes first, so days stay varied.
  final lastMet = <Domain, int>{};
  for (final (index, answer) in record.answers.indexed) {
    if (domainOf[answer.sceneId] case final domain?) lastMet[domain] = index;
  }
  int metAt(Quest quest) => lastMet[quest.domain] ?? -1;
  final quest = unmet
      .where((quest) => quest.level == easiest)
      .reduce((a, b) => metAt(b) < metAt(a) ? b : a);
  return Lesson(quest, quest.scene);
}

/// Whether today's answer to [sceneId] was about an idea met on an earlier
/// day.
bool _wasReview(String sceneId, List<Quest> quests, LearningRecord record) {
  final quest = quests
      .where(
        (quest) =>
            quest.id == sceneId ||
            quest.reviews.any((scene) => scene.id == sceneId),
      )
      .firstOrNull;
  if (quest == null) return false;
  final scenes = {
    for (final other in quests)
      if (other.concept == quest.concept)
        for (final scene in [other.scene, ...other.reviews]) scene.id,
  };
  return record.answers.any(
    (answer) => scenes.contains(answer.sceneId) && answer.day < record.today,
  );
}
