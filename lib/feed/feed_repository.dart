import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/database.dart';

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => FeedRepository(ref.watch(databaseProvider)),
);

class FeedRepository {
  FeedRepository(this._db);
  final SideQuestDatabase _db;

  static const _positionKey = 'feed_position';

  /// The quest IDs planned for [day]. The first call of the day stores what
  /// [choose] returns, and later calls return the same plan.
  Future<List<String>> dailyPlan(
    DateTime day, {
    required Iterable<String> Function() choose,
  }) => _db.transaction(() async {
    final key = day.toIso8601String().substring(0, 10);
    final stored =
        await (_db.select(_db.dailyRecommendations)
              ..where((tbl) => tbl.dateKey.equals(key))
              ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
            .get();
    if (stored.isNotEmpty) {
      return [for (final row in stored) row.sidequestId];
    }
    final chosen = choose().toList();
    await _db.batch(
      (batch) => batch.insertAll(_db.dailyRecommendations, [
        for (final (position, id) in chosen.indexed)
          DailyRecommendationsCompanion.insert(
            dateKey: key,
            position: position,
            sidequestId: id,
          ),
      ]),
    );
    return chosen;
  });

  /// The quest the user was last looking at.
  Future<String?> position() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((tbl) => tbl.key.equals(_positionKey))).getSingleOrNull();
    return row?.value;
  }

  Future<void> savePosition(String questId) => _db
      .into(_db.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(
          key: _positionKey,
          value: questId,
          updatedAt: Value(DateTime.now()),
        ),
      );
}
