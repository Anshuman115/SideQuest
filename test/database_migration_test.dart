import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/content/quest.dart';
import 'package:sidequest/progress/day.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sqlite3/sqlite3.dart';

final _day = DateTime(2026, 8, 2, 23, 30);
final _seconds = _day.millisecondsSinceEpoch ~/ 1000;

/// A database as version 7 of the app left it, with one record of everything
/// the user could create.
Database _version7() => sqlite3.openInMemory()
  ..execute(File('test/fixtures/schema_v7.sql').readAsStringSync())
  ..execute('''
    INSERT INTO user_sidequest_interactions VALUES
      ('whatsapp-group', 'depends-fanout', $_seconds, $_seconds, 2, $_seconds),
      ('celebrity-post', 'some-wrong-choice', $_seconds, $_seconds, 1,
        $_seconds);
    INSERT INTO bookmarks (sidequest_id) VALUES ('whatsapp-group');
    INSERT INTO daily_recommendations
      VALUES ('2026-08-02', 0, 'whatsapp-group');
    INSERT INTO app_settings (key, value)
      VALUES ('feed_position', 'whatsapp-group');
    INSERT INTO interview_sessions (id, topic, updated_at) VALUES
      ('old', 'Design Uber', 1), ('s', 'Design Uber', 2),
      ('empty', 'Design Uber', 3);
    INSERT INTO interview_messages (id, session_id, step, content) VALUES
      ('o-0', 'old', 0, 'An older try.'),
      ('s-0', 's', 0, 'Match riders.'),
      ('s-4', 's', 4, 'Cells on a map.'),
      ('s-2', 's', 2, 'POST /rides');
    INSERT INTO mentor_messages (id, sidequest_id, role, content)
      VALUES ('m', 'whatsapp-group', 'assistant', 'Store it once.');
    PRAGMA user_version = 7;
  ''');

SideQuestDatabase _open(Database raw) =>
    SideQuestDatabase.forTesting(NativeDatabase.opened(raw));

Map<String, String> _schemaOf(Database raw) => {
  for (final table in raw.select(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
  ))
    table['name'] as String: raw
        .select('PRAGMA table_info(${table['name']})')
        .map((column) => (column.values.toList()..removeAt(0)).join(' '))
        .join(', '),
};

void main() {
  test('everything the user did in version 7 survives', () async {
    final database = _open(_version7());
    addTearDown(database.close);

    final answers = await database.select(database.answers).get();
    expect(
      [for (final answer in answers) (answer.sceneId, answer.verdict)],
      [('whatsapp-group', Verdict.fits), ('celebrity-post', Verdict.breaks)],
    );
    expect(answers.first.day, Day.of(_day).number);
    expect(answers.first.answeredAt, _day);

    final saved = await database.select(database.bookmarks).getSingle();
    expect(saved.sidequestId, 'whatsapp-group');
    final message = await database.select(database.mentorMessages).getSingle();
    expect(message.content, 'Store it once.');

    final designs = await database.select(database.designAnswers).get();
    expect(
      {for (final row in designs) (row.briefId, row.section): row.content},
      {
        ('ride-matching', 'needs'): 'Match riders.',
        ('ride-matching', 'design'): 'POST /rides\n\nCells on a map.',
      },
    );
    expect(await database.setting('feed_position'), isNull);
  });

  test('an upgraded database matches a new one', () async {
    final version8 = _version7()
      ..execute('''
        DROP TABLE sidequest_concepts;
        DROP TABLE sidequest_options;
        DROP TABLE concept_relationships;
        DROP TABLE sidequests;
        DROP TABLE concepts;
        PRAGMA user_version = 8;
      ''');
    final version3 = _version7()
      ..execute('''
        DROP TABLE interview_reviews;
        DROP TABLE interview_messages;
        DROP TABLE interview_sessions;
        DROP TABLE mentor_messages;
        DROP TABLE app_settings;
        PRAGMA user_version = 3;
      ''');
    final schemas = <Map<String, String>>[];
    for (final raw in [
      sqlite3.openInMemory(),
      _version7(),
      version8,
      version3,
    ]) {
      final database = SideQuestDatabase.forTesting(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      await database.customSelect('SELECT 1').get();
      await database.close();
      schemas.add(_schemaOf(raw));
      raw.dispose();
    }

    for (final schema in schemas) {
      expect(schema, schemas.first);
    }
  });
}
