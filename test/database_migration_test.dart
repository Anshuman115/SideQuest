import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/feed/feed_repository.dart';
import 'package:sidequest/interview/interview_repository.dart';
import 'package:sidequest/learning/progress_repository.dart';
import 'package:sidequest/mentor/mentor.dart';
import 'package:sidequest/saved/bookmark_repository.dart';
import 'package:sidequest/storage/database.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support.dart';

final _day = DateTime(2026, 8, 2);
final _seconds = _day.millisecondsSinceEpoch ~/ 1000;

/// A database as version 7 of the app left it, with one record of everything
/// the user can create.
Database _version7() => sqlite3.openInMemory()
  ..execute(File('test/fixtures/schema_v7.sql').readAsStringSync())
  ..execute('''
    INSERT INTO concepts (id, slug, name, category, short_definition,
        eli5_definition, technical_definition, color)
      VALUES ('kafka', 'kafka', 'Kafka', 'messaging', 'd', 'e', 't', 1);
    INSERT INTO user_concept_states (concept_id, exposure_count,
        correct_answers, incorrect_answers, mastery_score, confidence_score,
        first_seen_at, last_seen_at, next_review_at)
      VALUES ('kafka', 4, 3, 1, .75, .75, $_seconds, $_seconds, $_seconds);
    INSERT INTO user_sidequest_interactions
      VALUES ('whatsapp-group', 'a', $_seconds, $_seconds, 2, $_seconds);
    INSERT INTO bookmarks (sidequest_id) VALUES ('whatsapp-group');
    INSERT INTO daily_recommendations
      VALUES ('2026-08-02', 0, 'whatsapp-group');
    INSERT INTO app_settings (key, value)
      VALUES ('feed_position', 'whatsapp-group');
    INSERT INTO interview_sessions (id, topic) VALUES ('s', 'Design Uber');
    INSERT INTO interview_messages (id, session_id, step, content)
      VALUES ('s-0', 's', 0, 'Match riders.');
    INSERT INTO interview_reviews (session_id, step, provider, model, rating,
        summary, strengths, gaps, incorrect_assumptions, follow_up)
      VALUES ('s', 0, 'groq', 'm', 4, 'Good.', '["Scope"]', '["Scale"]', '[]',
        'Why?');
    INSERT INTO mentor_messages (id, sidequest_id, role, content)
      VALUES ('m', 'whatsapp-group', 'assistant', 'It decouples fan-out.');
    PRAGMA user_version = 7;
  ''');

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
    final database = SideQuestDatabase.forTesting(
      NativeDatabase.opened(_version7()),
    );
    addTearDown(database.close);

    final progress = ProgressRepository(database);
    final kafka = (await progress.watchConceptStates().first)['kafka']!;
    expect((kafka.correct, kafka.incorrect), (3, 1));
    expect(kafka.mastery, .75);
    expect(kafka.lastSeen, _day);
    expect(kafka.nextReviewAt, _day);
    final entry = (await progress.watchHistory().first).single;
    expect(entry.questId, 'whatsapp-group');
    expect(entry.reopenCount, 2);
    expect(entry.completedAt, _day);

    expect(await BookmarkRepository(database).watchBookmarkedIds().first, {
      'whatsapp-group',
    });

    final feed = FeedRepository(database);
    expect(await feed.position(), 'whatsapp-group');
    expect(await feed.dailyPlan(_day, choose: () => fail('chose again')), [
      'whatsapp-group',
    ]);

    final interview = InterviewRepository(database);
    expect((await interview.watchSessions().first).single.topic, 'Design Uber');
    expect(
      (await interview.watchAnswers('s').first).single.content,
      'Match riders.',
    );
    final review = (await interview.watchReviews('s').first)[0]!;
    expect(review.rating, 4);
    expect(review.strengths, ['Scope']);

    final mentor = Mentor(database, aiClient((_) async => fail('no network')));
    final message =
        (await mentor.watchTranscript('whatsapp-group').first).single;
    expect(message.role, MentorRole.assistant);
  });

  test('an upgraded database matches a new one', () async {
    final upgraded = _version7();
    final fresh = sqlite3.openInMemory();
    for (final raw in [upgraded, fresh]) {
      final database = SideQuestDatabase.forTesting(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      await database.customSelect('SELECT 1').get();
      await database.close();
    }

    expect(_schemaOf(upgraded), _schemaOf(fresh));
  });

  test('a version 5 install gains reviews and a feed position', () async {
    final raw = _version7()
      ..execute('''
        DROP TABLE interview_reviews;
        DROP TABLE app_settings;
        PRAGMA user_version = 5;
      ''');
    final database = SideQuestDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(database.close);

    final interview = InterviewRepository(database);
    expect(await interview.watchAnswers('s').first, hasLength(1));
    expect(await interview.watchReviews('s').first, isEmpty);
    await FeedRepository(database).savePosition('whatsapp-group');
    expect(await FeedRepository(database).position(), 'whatsapp-group');
  });
}
