import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/database.dart';
import 'brief.dart';

final designRepositoryProvider = Provider(
  (ref) => DesignRepository(ref.watch(databaseProvider)),
);

/// Everything written so far, by brief and part.
final designAnswersProvider = StreamProvider<Map<(String, String), String>>(
  (ref) => ref.watch(designRepositoryProvider).watchAnswers(),
);

final designChecksProvider = StreamProvider.autoDispose
    .family<Map<int, PointCheck>, (String, Part)>(
      (ref, key) =>
          ref.watch(designRepositoryProvider).watchChecks(key.$1, key.$2),
    );

/// The names are stored, so they must never change.
enum Coverage {
  covered('Covered'),
  partly('Partly covered'),
  missing('Missing');

  const Coverage(this.label);
  final String label;
}

class PointCheck {
  const PointCheck(this.coverage, [this.note]);
  final Coverage coverage;

  /// Why, when AI made the check.
  final String? note;
}

class DesignRepository {
  const DesignRepository(this._db);
  final SideQuestDatabase _db;

  Stream<Map<(String, String), String>> watchAnswers() => _db
      .select(_db.designAnswers)
      .watch()
      .map(
        (rows) => {
          for (final row in rows)
            if (row.content.isNotEmpty) (row.briefId, row.section): row.content,
        },
      );

  Stream<Map<int, PointCheck>> watchChecks(String briefId, Part part) =>
      (_db.select(_db.designChecks)..where(
            (row) => row.briefId.equals(briefId) & row.section.equals(part.id),
          ))
          .watch()
          .map(
            (rows) => {
              for (final row in rows)
                row.point: PointCheck(
                  Coverage.values.byName(row.coverage),
                  row.note,
                ),
            },
          );

  Future<void> saveAnswer(String briefId, Part part, String content) => _db
      .into(_db.designAnswers)
      .insertOnConflictUpdate(
        DesignAnswersCompanion.insert(
          briefId: briefId,
          section: part.id,
          content: content,
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> saveCheck(
    String briefId,
    Part part,
    int point,
    PointCheck check,
  ) => _db
      .into(_db.designChecks)
      .insertOnConflictUpdate(
        DesignChecksCompanion.insert(
          briefId: briefId,
          section: part.id,
          point: point,
          coverage: check.coverage.name,
          note: Value(check.note),
        ),
      );
}
