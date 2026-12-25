import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../quest/quest_actions.dart';
import '../quest/quest_cover.dart';
import '../quest/quest_view.dart';
import '../ui/page_fade.dart';
import 'day_done.dart';
import 'today.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayLessonProvider);
    final lesson = today.valueOrNull;
    return QuestCover(
      lesson: lesson,
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (lesson) {
            null => 'Today',
            final lesson when lesson.isReview => 'Review',
            final lesson => lesson.quest.domain.label,
          }),
          actions: [if (lesson != null) QuestActions(lesson)],
        ),
        body: PageFade(
          child: switch (today) {
            AsyncData(value: null) => const DayDone(),
            AsyncData(value: final lesson?) => QuestView(
              lesson: lesson,
              doneLabel: 'Next',
              onDone: ref.read(todayLessonProvider.notifier).next,
              onStop: ref.read(todayLessonProvider.notifier).stop,
            ),
            _ => const SizedBox.expand(),
          },
        ),
      ),
    );
  }
}
