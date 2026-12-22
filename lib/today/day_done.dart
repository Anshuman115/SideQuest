import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../progress/day.dart';
import '../progress/learning_record.dart';
import '../progress/progress_repository.dart';
import '../reminders/reminder_offer.dart';
import '../ui/layout.dart';
import '../ui/theme.dart';
import 'plan.dart';
import 'today.dart';

/// What today was about, and when it comes back.
class DayDone extends ConsumerWidget {
  const DayDone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(learningRecordProvider).requireValue;
    final learned = record.answers
        .where((answer) => answer.day == record.today)
        .map((answer) => lessons[answer.sceneId]?.quest)
        .nonNulls
        .toSet();
    final hasMore = nextLesson(quests, record, more: true) != null;
    final text = context.text;
    return Column(
      children: [
        Expanded(
          child: ReadingList(
            children: [
              Semantics(
                header: true,
                child: Para(
                  learned.isEmpty ? 'Nothing for today' : 'Done for today',
                  style: text.titleLarge,
                  top: 8,
                ),
              ),
              if (learned.isEmpty) Para(_nextReview(record), top: 8),
              const SizedBox(height: 8),
              for (final quest in learned)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Para(quest.title, style: text.bodySmall),
                      Para(
                        quest.takeaway,
                        style: text.bodyLarge!.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        top: 2,
                      ),
                      if (record.progress(quest.concept)?.due case final due?)
                        Para(
                          'Comes back ${due.seenFrom(record.today)}.',
                          style: text.bodySmall,
                          top: 4,
                        ),
                    ],
                  ),
                ),
              if (learned.isNotEmpty) const ReminderOffer(),
            ],
          ),
        ),
        if (hasMore)
          ActionBar(
            label: learned.isEmpty ? 'Start' : 'One more',
            onPressed: ref.read(todayLessonProvider.notifier).oneMore,
          ),
      ],
    );
  }

  static String _nextReview(LearningRecord record) => switch (nextReviewDay(
    record,
  )) {
    null => 'Take a quest whenever you like.',
    final Day day =>
      'You have met every idea here. The next review is ${day.seenFrom(record.today)}.',
  };
}
