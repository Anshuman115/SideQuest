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

  /// Runs again when the date changes. A quest that was started stays, unless
  /// it was answered on an earlier day and is due again.
  @override
  Future<Lesson?> build() async {
    final today = ref.watch(todayProvider);
    await ref.read(answersProvider.future);
    final database = ref.read(databaseProvider);
    if (await database.setting(_stoppedKey) == '${today.number}') return null;

    final lesson = lessons[await database.setting(_key)];
    if (lesson == null) return _choose();
    final isStarted =
        await database.setting('place/${lesson.scene.id}') != null;
    final record = ref.read(learningRecordProvider).requireValue;
    return isStarted && !record.asksAgain(lesson) ? lesson : _choose();
  }

  Future<void> next() async => _show(await _choose());

  /// Goes past the few that make a day.
  Future<void> oneMore() async {
    await ref.read(databaseProvider).saveSetting(_stoppedKey, null);
    _show(await _choose(more: true));
  }

  Future<void> stop() async {
    _show(null);
    await ref
        .read(databaseProvider)
        .saveSetting(_stoppedKey, '${ref.read(todayProvider).number}');
  }

  void _show(Lesson? lesson) => state = AsyncData(lesson);

  Future<Lesson?> _choose({bool more = false}) async {
    final lesson = nextLesson(
      quests,
      ref.read(learningRecordProvider).requireValue,
      more: more,
    );
    await ref.read(databaseProvider).saveSetting(_key, lesson?.scene.id);
    return lesson;
  }
}
