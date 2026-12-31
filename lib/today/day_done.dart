import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/catalog.dart';
import '../progress/day.dart';
import '../progress/learning_record.dart';
import '../progress/progress_repository.dart';
import '../reminders/reminder_offer.dart';
import '../ui/cover.dart';
import '../ui/cover_page.dart';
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
    final untried = quests
        .where((quest) => record.latest(quest.id) == null)
        .length;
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
                  style: text.headlineMedium,
                  top: 8,
                ),
              ),
              if (learned.isEmpty)
                Para(_nextReview(record), top: 8)
              else if (untried > 0)
                Para(
                  untried == 1
                      ? 'One quest is left that you have not tried.'
                      : 'There are $untried more quests you have not tried. '
                            'Stop here, or do as many as you like.',
                  top: 8,
                ),
              const SizedBox(height: 8),
              for (final quest in learned)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: CoverCard(
                    domain: quest.domain,
                    beside: CoverText(quest.title, style: text.bodyMedium),
                    below: [
                      CoverText(quest.takeaway, style: text.titleMedium),
                      if (record.progress(quest.concept)?.due case final due?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: CoverText(
                            'Comes back ${due.seenFrom(record.today)}.',
                            style: text.bodyMedium,
                          ),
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
            label: learned.isEmpty ? 'Start' : 'Keep going',
            onPressed: ref.read(todayLessonProvider.notifier).keepGoing,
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
