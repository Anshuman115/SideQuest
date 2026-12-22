import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/data/local/database.dart';
import 'package:sidequest/data/repositories/interview_repository.dart';
import 'package:sidequest/domain/ai_models.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('v5 interview answers survive the v7 app-settings migration', () async {
    final raw = sqlite3.openInMemory();
    raw.execute('''
      CREATE TABLE interview_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        topic TEXT NOT NULL,
        started_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
      CREATE TABLE interview_messages (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT NOT NULL,
        step INTEGER NOT NULL,
        content TEXT NOT NULL,
        created_at INTEGER NOT NULL
      );
      INSERT INTO interview_sessions
        (id, topic, started_at, updated_at)
        VALUES ('session-1', 'Design WhatsApp', 1, 1);
      INSERT INTO interview_messages
        (id, session_id, step, content, created_at)
        VALUES ('session-1-0', 'session-1', 0, 'Existing answer', 1);
      PRAGMA user_version = 5;
    ''');
    final database = SideQuestDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(database.close);
    final repository = InterviewRepository(database);

    final answers = await repository.watchMessages('session-1').first;
    expect(answers.single.content, 'Existing answer');

    await repository.saveReview(
      sessionId: 'session-1',
      step: 0,
      review: InterviewReview(
        provider: AiProvider.gemini,
        model: 'gemini-3.6-flash',
        rating: 4,
        summary: 'Strong answer.',
        strengths: const ['Clear scope.'],
        gaps: const ['Add an availability target.'],
        incorrectAssumptions: const [],
        followUp: 'How will offline delivery work?',
        reviewedAt: DateTime(2026, 8, 2),
      ),
    );

    expect((await repository.watchReviews('session-1').first)[0]?.rating, 4);
    final version = await database
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.data['user_version'], 7);
  });
}
