import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/side_quest.dart';
import '../learning/progress_repository.dart';

/// Saves an answer whose result is already on screen, so a failure only has to
/// offer another try.
Future<void> saveAnswer(
  BuildContext context,
  WidgetRef ref,
  SideQuest quest,
  QuestOption choice,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final progress = ref.read(progressRepositoryProvider);
  Future<void> save() async {
    try {
      await progress.recordAnswer(quest, choice);
    } on Exception {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Your answer was not saved.'),
          duration: const Duration(minutes: 5),
          action: SnackBarAction(label: 'Try again', onPressed: save),
        ),
      );
    }
  }

  await save();
}
