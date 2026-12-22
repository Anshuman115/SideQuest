import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/quest.dart';
import 'connection.dart';
import 'tables.dart';
import 'upgrade_to_9.dart';

part 'database.g.dart';

final databaseProvider = Provider<SideQuestDatabase>((ref) {
  final database = SideQuestDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Holds only what the user did. Quests and concepts are code, in
/// `lib/content`.
@DriftDatabase(
  tables: [
    Answers,
    AppSettings,
    Bookmarks,
    DesignAnswers,
    DesignChecks,
    MentorMessages,
  ],
)
class SideQuestDatabase extends _$SideQuestDatabase {
  SideQuestDatabase() : super(openDatabaseConnection('sidequest'));
  SideQuestDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) => transaction(() async {
      if (from < 9) await upgradeTo9(this, m, from);
    }),
  );

  Future<String?> setting(String key) async {
    final row = await (select(
      appSettings,
    )..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// A null [value] removes the setting.
  Future<void> saveSetting(String key, String? value) => value == null
      ? (delete(appSettings)..where((tbl) => tbl.key.equals(key))).go()
      : into(appSettings).insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: key,
            value: value,
            updatedAt: Value(DateTime.now()),
          ),
        );
}
