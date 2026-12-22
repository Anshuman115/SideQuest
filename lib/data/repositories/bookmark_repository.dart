import '../local/database.dart';

class BookmarkRepository {
  BookmarkRepository(this._db);
  final SideQuestDatabase _db;

  Stream<Set<String>> watchBookmarkedIds() => _db
      .select(_db.bookmarks)
      .watch()
      .map((rows) => rows.map((r) => r.sidequestId).toSet());

  Future<void> toggle(String sidequestId) async {
    final existing = await (_db.select(
      _db.bookmarks,
    )..where((tbl) => tbl.sidequestId.equals(sidequestId))).getSingleOrNull();

    if (existing != null) {
      await (_db.delete(
        _db.bookmarks,
      )..where((tbl) => tbl.sidequestId.equals(sidequestId))).go();
    } else {
      await _db
          .into(_db.bookmarks)
          .insert(BookmarksCompanion.insert(sidequestId: sidequestId));
    }
  }
}
