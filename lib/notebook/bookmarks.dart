import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/database.dart';

final bookmarkRepositoryProvider = Provider(
  (ref) => BookmarkRepository(ref.watch(databaseProvider)),
);

/// Saved quest IDs, newest first.
final bookmarksProvider = StreamProvider<List<String>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watch(),
);

class BookmarkRepository {
  const BookmarkRepository(this._database);
  final SideQuestDatabase _database;

  Stream<List<String>> watch() =>
      (_database.select(_database.bookmarks)..orderBy([
            (row) => OrderingTerm.desc(row.createdAt),
            (row) => OrderingTerm.desc(row.rowId),
          ]))
          .map((row) => row.sidequestId)
          .watch();

  Future<void> toggle(String questId) => _database.transaction(() async {
    final removed = await (_database.delete(
      _database.bookmarks,
    )..where((row) => row.sidequestId.equals(questId))).go();
    if (removed > 0) return;
    await _database
        .into(_database.bookmarks)
        .insert(BookmarksCompanion.insert(sidequestId: questId));
  });
}
