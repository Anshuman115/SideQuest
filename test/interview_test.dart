import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_client.dart';
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_protocol.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/interview/interview_repository.dart';
import 'package:sidequest/interview/interview_review.dart';
import 'package:sidequest/interview/interview_screen.dart';
import 'package:sidequest/interview/interview_steps.dart';

import 'support.dart';

Future<InterviewReview> _review(
  AiClient client, {
  List<String> previousAnswers = const [],
}) => reviewInterviewAnswer(
  client,
  configured(AiProvider.groq),
  topic: 'Design WhatsApp',
  step: interviewSteps.first,
  answer: 'Users can send messages.',
  previousAnswers: previousAnswers,
);

Future<void> _answerFirstStep(WidgetTester tester, String button) async {
  await tester.tap(find.text('WhatsApp'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'Durable delivery.');
  await scrollTo(tester, find.text(button));
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
}

void main() {
  test('the reviewer sees the question, the answer and earlier ones', () async {
    late String prompt;
    final client = aiClient((request) async {
      prompt = jsonDecode(request.body)['messages'][1]['content'] as String;
      return groqReply(jsonEncode(reviewJson()));
    });

    final review = await _review(client, previousAnswers: ['Ten users.']);

    expect(review.rating, 3);
    expect(review.gaps, ['Define measurable reliability targets.']);
    for (final part in [
      'Design WhatsApp',
      interviewSteps.first.prompt,
      interviewSteps.first.checkpoints.first,
      'Users can send messages.',
      '1. Ten users.',
    ]) {
      expect(prompt, contains(part));
    }
  });

  test('a review inside a Markdown fence is accepted', () async {
    final client = aiClient(
      (_) async => groqReply('```json\n${jsonEncode(reviewJson())}\n```'),
    );

    expect((await _review(client)).rating, 3);
  });

  for (final (name, reply) in [
    ('prose', 'Looks good to me.'),
    ('a list', '[]'),
    ('a rating out of range', jsonEncode(reviewJson(rating: 99))),
    ('a fractional rating', jsonEncode(reviewJson(rating: 3.5))),
    ('no gaps', jsonEncode({...reviewJson(), 'gaps': <String>[]})),
    ('a blank summary', jsonEncode({...reviewJson(), 'summary': ' '})),
  ]) {
    test('feedback with $name is refused', () async {
      await expectLater(
        _review(aiClient((_) async => groqReply(reply))),
        throwsA(
          isA<AiException>().having(
            (error) => error.message,
            'message',
            contains('invalid format'),
          ),
        ),
      );
    });
  }

  test('changing an answer removes the review of the old text', () async {
    final repository = InterviewRepository(openTestDatabase());
    final session = await repository.start('Design WhatsApp');
    final review = await _review(
      aiClient((_) async => groqReply(jsonEncode(reviewJson()))),
    );
    for (final step in [0, 1]) {
      await repository.saveAnswer(session.id, InterviewAnswer(step, 'First.'));
      await repository.saveReview(session.id, step, review);
    }

    await repository.saveAnswer(session.id, const InterviewAnswer(0, 'New.'));

    final answers = await repository.watchAnswers(session.id).first;
    expect(answers.map((answer) => answer.content), ['New.', 'First.']);
    expect((await repository.watchReviews(session.id).first).keys, [1]);
  });

  testWidgets('a failed review can be retried without losing the answer', (
    tester,
  ) async {
    var online = false;
    await pumpScreen(
      tester,
      const InterviewScreen(),
      database: openTestDatabase(),
      overrides: [
        aiConfigurationProvider.overrideWith(
          () => AiConfigurationNotifier(configured(AiProvider.groq)),
        ),
        aiClientProvider.overrideWithValue(
          aiClient(
            (_) async => online
                ? groqReply(jsonEncode(reviewJson()))
                : http.Response('', 503),
          ),
        ),
      ],
    );

    await _answerFirstStep(tester, 'Save and review with Groq');
    expect(find.text('Durable delivery.'), findsOneWidget);
    expect(find.textContaining('Groq is unavailable'), findsOneWidget);

    online = true;
    await scrollTo(tester, find.text('Review with Groq'));
    await tester.tap(find.text('Review with Groq'));
    await tester.pumpAndSettle();

    expect(find.text('Useful start with clear scope.'), findsOneWidget);
    expect(find.text('UNREVIEWED'), findsNothing);
    await closeScreen(tester);
  });

  testWidgets('answers are kept without a key and the session resumes', (
    tester,
  ) async {
    final database = openTestDatabase();
    await pumpScreen(tester, const InterviewScreen(), database: database);
    await _answerFirstStep(tester, 'Save without AI review');
    expect(find.textContaining('Add a Gemini key'), findsOneWidget);
    await closeScreen(tester);

    await pumpScreen(tester, const InterviewScreen(), database: database);
    await scrollTo(tester, find.text('Design WhatsApp'));
    await tester.tap(find.text('Design WhatsApp'));
    await tester.pumpAndSettle();

    expect(find.text('Durable delivery.'), findsOneWidget);
    expect(find.text('1 of ${interviewSteps.length}'), findsOneWidget);
    await closeScreen(tester);
  });
}
