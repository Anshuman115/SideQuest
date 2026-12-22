import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/data/local/database.dart';
import 'package:sidequest/data/repositories/progress_repository.dart';
import 'package:sidequest/data/seed_data.dart';

void main() {
  test(
    'opened quest remains available through the persisted history stream',
    () async {
      final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ProgressRepository(database);
      final quest = quests.first;

      await repository.recordSeen(quest.id);

      expect(await repository.watchSeenQuestIds().first, contains(quest.id));
    },
  );

  test(
    'reopening a quest preserves one history entry and increments its count',
    () async {
      final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ProgressRepository(database);
      final quest = quests.first;

      await repository.recordSeen(quest.id);
      await repository.recordSeen(quest.id);

      final history = await repository.watchHistory().first;
      expect(history, hasLength(1));
      expect(history.single.reopenCount, 1);
    },
  );

  test('feed position survives a fresh repository instance', () async {
    final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final firstRepository = ProgressRepository(database);

    await firstRepository.saveFeedPosition(quests[1].id);

    final secondRepository = ProgressRepository(database);
    expect(await secondRepository.savedFeedPosition(), quests[1].id);
  });
}
