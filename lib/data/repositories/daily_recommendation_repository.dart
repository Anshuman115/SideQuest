import 'package:drift/drift.dart';

import '../../domain/models.dart';
import '../../domain/recommendation_engine.dart';
import '../local/database.dart';

class DailyRecommendationRepository {
  DailyRecommendationRepository(this._db);
  final SideQuestDatabase _db;

  Stream<List<String>> watchToday({DateTime? now}) {
    final key = _dateKey(now ?? DateTime.now());
    return (_db.select(_db.dailyRecommendations)
          ..where((tbl) => tbl.dateKey.equals(key))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
        .watch()
        .map((rows) => rows.map((row) => row.sidequestId).toList());
  }

  Future<void> ensureToday({
    required List<SideQuest> quests,
    required Map<String, ConceptState> states,
    required Set<String> completed,
    DateTime? now,
  }) async {
    final time = now ?? DateTime.now();
    final key = _dateKey(time);
    final existing = await (_db.select(
      _db.dailyRecommendations,
    )..where((tbl) => tbl.dateKey.equals(key))).get();
    if (existing.isNotEmpty) return;
    final ranked = const RecommendationEngine()
        .rank(
          candidates: quests,
          conceptStates: states,
          completedQuestIds: completed,
          now: time,
        )
        .take(3)
        .toList();
    if (ranked.isEmpty) return;
    await _db.batch(
      (batch) => batch.insertAll(
        _db.dailyRecommendations,
        ranked.indexed.map(
          (entry) => DailyRecommendationsCompanion.insert(
            dateKey: key,
            position: entry.$1,
            sidequestId: entry.$2.id,
          ),
        ),
      ),
    );
  }

  String _dateKey(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}
