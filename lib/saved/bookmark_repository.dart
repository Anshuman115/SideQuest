import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/database.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(ref.watch(databaseProvider)),
);
final bookmarkedIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchBookmarkedIds(),
);

class BookmarkRepository {
  BookmarkRepository(this._db);
  final SideQuestDatabase _db;

  Stream<Set<String>> watchBookmarkedIds() => _db
      .select(_db.bookmarks)
      .watch()
      .map((rows) => {for (final row in rows) row.sidequestId});

  Future<void> toggle(String questId) async {
    final removed = await (_db.delete(
      _db.bookmarks,
    )..where((tbl) => tbl.sidequestId.equals(questId))).go();
    if (removed > 0) return;
    await _db
        .into(_db.bookmarks)
        .insert(BookmarksCompanion.insert(sidequestId: questId));
  }
}
