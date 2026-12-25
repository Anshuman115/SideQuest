import 'package:flutter/material.dart';

import '../content/quest.dart';
import 'quest_actions.dart';
import 'quest_cover.dart';
import 'quest_view.dart';

Future<void> openQuest(BuildContext context, Lesson lesson) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => QuestScreen(lesson)));

/// One quest opened from Explore, the Notebook or a concept.
class QuestScreen extends StatelessWidget {
  const QuestScreen(this.lesson, {super.key});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) => QuestCover(
    lesson: lesson,
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(lesson.isReview ? 'Review' : lesson.quest.title),
        actions: [QuestActions(lesson)],
      ),
      body: QuestView(
        lesson: lesson,
        onDone: () => Navigator.of(context).pop(),
      ),
    ),
  );
}
