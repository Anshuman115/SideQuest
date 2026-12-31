import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../content/quest.dart';
import '../progress/progress_repository.dart';
import '../storage/database.dart';
import 'plan.dart';

/// The quest or review Today shows, or null when the day is over.
final todayLessonProvider = AsyncNotifierProvider<TodayLesson, Lesson?>(
  TodayLesson.new,
);

class TodayLesson extends AsyncNotifier<Lesson?> {
  static const _key = 'today_lesson';
  static const _stoppedKey = 'today_stopped';
  static const _moreKey = 'today_more';

  /// Whether the person chose to go past the few that make a day.
  bool _more = false;

  /// Whether nothing follows the lesson that was just answered.
  bool get isLast =>
      nextLesson(
        quests,
        ref.read(learningRecordProvider).requireValue,
        more: _more,
      ) ==
      null;

  /// Runs again when the date changes. A quest that was started stays, unless
  /// it was answered on an earlier day and is due again.
  @override
  Future<Lesson?> build() async {
    final today = ref.watch(todayProvider);
    await ref.read(answersProvider.future);
    final database = ref.read(databaseProvider);
    _more = await database.setting(_moreKey) == '${today.number}';
    if (await database.setting(_stoppedKey) == '${today.number}') return null;

    final lesson = lessons[await database.setting(_key)];
    if (lesson == null) return _choose();
    final isStarted =
        await database.setting('place/${lesson.scene.id}') != null;
    final record = ref.read(learningRecordProvider).requireValue;
    return isStarted && !record.asksAgain(lesson) ? lesson : _choose();
  }

  Future<void> next() async => _show(await _choose());

  /// Goes past the few that make a day, until the person stops.
  Future<void> keepGoing() async {
    _more = true;
    final database = ref.read(databaseProvider);
    await database.saveSetting(_stoppedKey, null);
    await database.saveSetting(_moreKey, '${ref.read(todayProvider).number}');
    _show(await _choose());
  }

  Future<void> stop() async {
    _show(null);
    await ref
        .read(databaseProvider)
        .saveSetting(_stoppedKey, '${ref.read(todayProvider).number}');
  }

  void _show(Lesson? lesson) => state = AsyncData(lesson);

  Future<Lesson?> _choose() async {
    final lesson = nextLesson(
      quests,
      ref.read(learningRecordProvider).requireValue,
      more: _more,
    );
    await ref.read(databaseProvider).saveSetting(_key, lesson?.scene.id);
    return lesson;
  }
}
