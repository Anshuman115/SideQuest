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

  /// Runs again when the date changes. A quest that was started stays.
  @override
  Future<Lesson?> build() async {
    ref.watch(todayProvider);
    await ref.read(answersProvider.future);
    final database = ref.read(databaseProvider);
    final id = await database.setting(_key);
    final isStarted = id != null && await database.setting('place/$id') != null;
    return isStarted && lessons.containsKey(id) ? lessons[id] : _choose();
  }

  Future<void> next() async => _show(await _choose());

  /// Goes past the few that make a day.
  Future<void> oneMore() async => _show(await _choose(more: true));

  void stop() => _show(null);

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
