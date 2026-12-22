import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../local/database.dart';

class MentorRepository {
  MentorRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();
  final SideQuestDatabase _db;
  final Uuid _uuid;
  Stream<List<MentorMessageRow>> watchMessages(String sidequestId) =>
      (_db.select(_db.mentorMessages)
            ..where((tbl) => tbl.sidequestId.equals(sidequestId))
            ..orderBy([(tbl) => OrderingTerm.asc(tbl.createdAt)]))
          .watch();
  Future<void> add({
    required String sidequestId,
    required String role,
    required String content,
  }) => _db
      .into(_db.mentorMessages)
      .insert(
        MentorMessagesCompanion.insert(
          id: _uuid.v4(),
          sidequestId: sidequestId,
          role: role,
          content: content,
        ),
      );
  Future<int> countRecentRequests({
    Duration window = const Duration(minutes: 1),
  }) async =>
      (_db.select(_db.mentorMessages)..where(
            (tbl) =>
                tbl.role.equals('user') &
                tbl.createdAt.isBiggerOrEqualValue(
                  DateTime.now().subtract(window),
                ),
          ))
          .get()
          .then((rows) => rows.length);
}
