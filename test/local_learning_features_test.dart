import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidequest/data/local/database.dart';
import 'package:sidequest/data/repositories/content_repository.dart';
import 'package:sidequest/data/repositories/daily_recommendation_repository.dart';
import 'package:sidequest/data/repositories/interview_repository.dart';
import 'package:sidequest/data/repositories/mentor_repository.dart';
import 'package:sidequest/data/seed_data.dart';
import 'package:sidequest/data/source_catalog.dart';
import 'package:sidequest/domain/ai_models.dart';

void main() {
  test('ships at least thirty curated SideQuests', () {
    expect(quests.length, greaterThanOrEqualTo(30));
    expect(concepts.length, greaterThanOrEqualTo(30));
  });

  test('every named source has a direct URL', () {
    final namedSources = quests.expand((quest) => quest.sources).toSet();
    expect(namedSources.difference(sourceUrls.keys.toSet()), isEmpty);
  });

  test('audited explanations retain their corrected guarantees', () {
    final exactlyOnce = quests.firstWhere(
      (quest) => quest.id == 'webhook-exactly-once-illusion',
    );
    final readReceipts = quests.firstWhere(
      (quest) => quest.id == 'chat-read-receipts-at-scale',
    );
    final surge = quests.firstWhere(
      (quest) => quest.id == 'surge-pricing-live-calculation',
    );

    expect(exactlyOnce.answer, contains('transactional boundary'));
    expect(readReceipts.tradeoff, contains('exact seen-by list'));
    expect(surge.status.name, 'engineeringInference');
  });

  test('content seeding is safe to run on every app launch', () async {
    final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final content = ContentRepository(database);
    await content.seedIfEmpty();
    await content.seedIfEmpty();
    expect((await content.allSideQuests()).length, quests.length);
    expect(
      (await content.allConcepts())
          .firstWhere((concept) => concept.id == 'load-balancing')
          .whenNotToUse,
      isNotEmpty,
    );
  });

  test(
    'content seeding refreshes corrected content for existing installs',
    () async {
      final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final content = ContentRepository(database);
      await content.seedIfEmpty();
      await database.customUpdate(
        'UPDATE sidequests SET answer_explanation = ? WHERE id = ?',
        variables: [
          const Variable<String>('stale answer'),
          const Variable<String>('webhook-exactly-once-illusion'),
        ],
        updates: {database.sidequests},
      );

      await content.seedIfEmpty();
      final refreshed = (await content.allSideQuests()).firstWhere(
        (quest) => quest.id == 'webhook-exactly-once-illusion',
      );
      expect(refreshed.answer, isNot('stale answer'));
    },
  );

  test('daily recommendations stay stable for the same day', () async {
    final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final content = ContentRepository(database);
    await content.seedIfEmpty();
    final repository = DailyRecommendationRepository(database);
    final now = DateTime(2026, 7, 31);

    await repository.ensureToday(
      quests: await content.allSideQuests(),
      states: const {},
      completed: const {},
      now: now,
    );
    final first = await repository.watchToday(now: now).first;
    await repository.ensureToday(
      quests: (await content.allSideQuests()).reversed.toList(),
      states: const {},
      completed: const {},
      now: now,
    );
    final second = await repository.watchToday(now: now).first;

    expect(first, hasLength(3));
    expect(second, first);
  });

  test('interview answers and mentor transcripts persist locally', () async {
    final database = SideQuestDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final interview = InterviewRepository(database);
    final session = await interview.start('Design WhatsApp');
    await interview.saveAnswer(
      sessionId: session,
      step: 0,
      content: 'Keep messages durable.',
    );
    expect(
      (await interview.watchMessages(session).first).single.content,
      'Keep messages durable.',
    );
    await interview.saveReview(
      sessionId: session,
      step: 0,
      review: InterviewReview(
        provider: AiProvider.groq,
        model: 'openai/gpt-oss-120b',
        rating: 3,
        summary: 'A useful start.',
        strengths: const ['Durability was identified.'],
        gaps: const ['Define the delivery guarantee.'],
        incorrectAssumptions: const [],
        followUp: 'How will retries avoid duplicates?',
        reviewedAt: DateTime(2026, 8, 2),
      ),
    );
    final persistedReview = (await interview.watchReviews(session).first)[0]!;
    expect(persistedReview.provider, AiProvider.groq);
    expect(persistedReview.rating, 3);
    expect(persistedReview.model, 'openai/gpt-oss-120b');

    await interview.saveAnswer(
      sessionId: session,
      step: 0,
      content: 'Keep messages durable and make retries idempotent.',
    );
    expect(await interview.watchReviews(session).first, isEmpty);

    final mentor = MentorRepository(database);
    await mentor.add(
      sidequestId: 'whatsapp-group',
      role: 'user',
      content: 'Why Kafka?',
    );
    await mentor.add(
      sidequestId: 'whatsapp-group',
      role: 'assistant',
      content: 'It decouples fan-out.',
    );
    expect(await mentor.countRecentRequests(), 1);
    expect((await mentor.watchMessages('whatsapp-group').first), hasLength(2));
  });
}
