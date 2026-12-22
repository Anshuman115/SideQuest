import 'package:drift/drift.dart';

import '../../domain/models.dart';
import '../local/database.dart';
import '../local/mappers.dart';
import '../quest_editorial.dart';
import '../seed_data.dart' as seed;

/// Reads curated reference content (concepts + sidequests) from the local
/// Drift cache; the only content read path the UI uses. The cache is
/// refreshed from seed_data.dart via [seedIfEmpty] on launch. Upserts let an
/// app update correct curated content without deleting local user progress.
class ContentRepository {
  ContentRepository(this._db);
  final SideQuestDatabase _db;

  Future<bool> get hasContent async =>
      (await _db.select(_db.concepts).get()).isNotEmpty;

  Future<void> seedIfEmpty() async {
    final editorialQuests = seed.quests.map(editorialQuest).toList();
    await _db.batch((b) {
      b.insertAllOnConflictUpdate(
        _db.concepts,
        seed.concepts.map(conceptToCompanion),
      );
      b.insertAllOnConflictUpdate(
        _db.conceptRelationships,
        seed.conceptRelationships.map(
          (r) => ConceptRelationshipsCompanion.insert(
            conceptId: r.conceptId,
            relatedConceptId: r.relatedConceptId,
            relationshipType: r.relationshipType,
          ),
        ),
      );
      b.insertAllOnConflictUpdate(
        _db.sidequests,
        editorialQuests.map(sideQuestToCompanion),
      );
      for (final quest in editorialQuests) {
        b.insertAllOnConflictUpdate(
          _db.sidequestOptions,
          quest.options.asMap().entries.map(
            (entry) => SidequestOptionsCompanion.insert(
              id: entry.value.id ?? '${quest.id}-opt-${entry.key}',
              sidequestId: quest.id,
              label: entry.value.label,
              explanation: entry.value.feedback,
              isCorrect: entry.value.isCorrect,
              position: entry.key,
            ),
          ),
        );
        b.insertAllOnConflictUpdate(
          _db.sidequestConcepts,
          quest.concepts.map(
            (conceptId) => SidequestConceptsCompanion.insert(
              sidequestId: quest.id,
              conceptId: conceptId,
            ),
          ),
        );
      }
    });
  }

  Stream<List<Concept>> watchConcepts() => _db
      .select(_db.concepts)
      .watch()
      .map((rows) => rows.map(conceptFromRow).toList());

  Future<List<Concept>> allConcepts() async =>
      (await _db.select(_db.concepts).get()).map(conceptFromRow).toList();

  Stream<List<SideQuest>> watchSideQuests() {
    final query = _db.select(_db.sidequests);
    return query.watch().asyncMap(_hydrateSideQuests);
  }

  Future<List<SideQuest>> allSideQuests() async =>
      _hydrateSideQuests(await _db.select(_db.sidequests).get());

  Future<List<SideQuest>> _hydrateSideQuests(List<SidequestRow> rows) async {
    final result = <SideQuest>[];
    for (final row in rows) {
      final optionRows =
          await (_db.select(_db.sidequestOptions)
                ..where((tbl) => tbl.sidequestId.equals(row.id))
                ..orderBy([(tbl) => OrderingTerm.asc(tbl.position)]))
              .get();
      final conceptLinks = await (_db.select(
        _db.sidequestConcepts,
      )..where((tbl) => tbl.sidequestId.equals(row.id))).get();
      result.add(
        sideQuestFromRow(
          row,
          optionRows.map(questOptionFromRow).toList(),
          conceptLinks.map((c) => c.conceptId).toList(),
        ),
      );
    }
    return result;
  }
}
