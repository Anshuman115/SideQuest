import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sidequest/data/seed_data.dart';
import 'package:sidequest/domain/ai_models.dart';
import 'package:sidequest/services/ai_mentor_service.dart';
import 'package:sidequest/services/ai_provider_client.dart';

void main() {
  test(
    'Gemini mentor uses the selected key and current API contract',
    () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'modelVersion': 'gemini-3.5-flash-lite-001',
            'candidates': [
              {
                'finishReason': 'STOP',
                'content': {
                  'parts': [
                    {'text': 'Use an idempotency key.'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final service = AiMentorService(client: client, retryDelay: (_) async {});

      final answer = await service.ask(
        quest: quests.first,
        question: 'How do retries stay safe?',
        configuration: const AiConfiguration(
          provider: AiProvider.gemini,
          geminiApiKey: 'gemini-secret',
          geminiModel: 'gemini-3.5-flash-lite',
        ),
      );

      expect(answer, 'Use an idempotency key.');
      expect(captured.url.host, 'generativelanguage.googleapis.com');
      expect(
        captured.url.path,
        contains('gemini-3.5-flash-lite:generateContent'),
      );
      expect(captured.headers['x-goog-api-key'], 'gemini-secret');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['systemInstruction'], isNotNull);
      expect(body['generationConfig'], containsPair('maxOutputTokens', 900));
    },
  );

  test(
    'Groq returns locally validated structured interview feedback',
    () async {
      late http.Request captured;
      final reviewJson = {
        'rating': 3,
        'summary': 'Good start, but the availability target is missing.',
        'strengths': ['Clearly scoped one-to-one messaging.'],
        'gaps': ['Add latency and availability targets.'],
        'incorrectAssumptions': <String>[],
        'followUp': 'What delivery guarantee does the product require?',
      };
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'model': 'openai/gpt-oss-20b',
            'choices': [
              {
                'finish_reason': 'stop',
                'message': {'content': jsonEncode(reviewJson)},
              },
            ],
          }),
          200,
        );
      });
      final service = AiMentorService(client: client, retryDelay: (_) async {});

      final review = await service.reviewInterviewAnswer(
        topic: 'Design WhatsApp',
        stepLabel: 'Requirements',
        prompt: 'What must the system do?',
        checkpoints: const ['Core flows', 'Quality targets'],
        answer: 'Users can send one-to-one messages.',
        previousAnswers: const [],
        configuration: const AiConfiguration(
          provider: AiProvider.groq,
          groqApiKey: 'groq-secret',
          groqModel: 'openai/gpt-oss-20b',
        ),
      );

      expect(review.rating, 3);
      expect(review.gaps, contains('Add latency and availability targets.'));
      expect(review.provider, AiProvider.groq);
      expect(
        captured.url.toString(),
        'https://api.groq.com/openai/v1/chat/completions',
      );
      expect(captured.headers['authorization'], 'Bearer groq-secret');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['model'], 'openai/gpt-oss-20b');
      expect(
        (body['response_format'] as Map<String, dynamic>)['type'],
        'json_schema',
      );
    },
  );

  test(
    'Gemini structured reviews use the non-deprecated responseFormat',
    () async {
      late Map<String, dynamic> capturedBody;
      final client = MockClient((request) async {
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'finishReason': 'STOP',
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'rating': 4,
                        'summary': 'Strong answer.',
                        'strengths': ['Clear requirements.'],
                        'gaps': ['State an availability target.'],
                        'incorrectAssumptions': <String>[],
                        'followUp': 'What happens during a region failure?',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });
      final service = AiMentorService(client: client, retryDelay: (_) async {});

      await service.reviewInterviewAnswer(
        topic: 'Design Dropbox',
        stepLabel: 'Requirements',
        prompt: 'What must the system do?',
        checkpoints: const ['Core flows'],
        answer: 'Synchronize files across devices.',
        previousAnswers: const [],
        configuration: const AiConfiguration(
          provider: AiProvider.gemini,
          geminiApiKey: 'key',
        ),
      );

      final generation =
          capturedBody['generationConfig'] as Map<String, dynamic>;
      expect(generation, contains('responseFormat'));
      expect(generation, isNot(contains('responseSchema')));
    },
  );

  test('provider authentication errors are safe and actionable', () async {
    final client = MockClient((request) async => http.Response('{}', 401));
    final service = AiMentorService(client: client, retryDelay: (_) async {});

    expect(
      () => service.testConnection(
        const AiConfiguration(provider: AiProvider.groq, groqApiKey: 'wrong'),
      ),
      throwsA(
        isA<AiMentorException>().having(
          (error) => error.message,
          'message',
          contains('rejected the API key'),
        ),
      ),
    );
  });

  test('transient rate limits are retried then reported', () async {
    var attempts = 0;
    final client = MockClient((request) async {
      attempts++;
      return http.Response('{}', 429);
    });
    final service = AiMentorService(client: client, retryDelay: (_) async {});

    await expectLater(
      service.testConnection(
        const AiConfiguration(provider: AiProvider.gemini, geminiApiKey: 'key'),
      ),
      throwsA(isA<AiMentorException>()),
    );
    expect(attempts, 3);
  });

  test('unsupported provider model is rejected before network I/O', () async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      return http.Response('{}', 200);
    });
    final service = AiMentorService(client: client, retryDelay: (_) async {});

    await expectLater(
      service.testConnection(
        const AiConfiguration(
          provider: AiProvider.gemini,
          geminiApiKey: 'key',
          geminiModel: 'openai/gpt-oss-20b',
        ),
      ),
      throwsA(
        isA<AiMentorException>().having(
          (error) => error.message,
          'message',
          contains('unsupported'),
        ),
      ),
    );
    expect(requests, 0);
  });

  test(
    'malformed model feedback is never persisted as a valid review',
    () async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode({
            'model': 'openai/gpt-oss-120b',
            'choices': [
              {
                'finish_reason': 'stop',
                'message': {'content': '{"rating": 99}'},
              },
            ],
          }),
          200,
        ),
      );
      final service = AiMentorService(client: client, retryDelay: (_) async {});

      await expectLater(
        service.reviewInterviewAnswer(
          topic: 'Design Uber',
          stepLabel: 'Scale',
          prompt: 'Estimate scale.',
          checkpoints: const ['Peak QPS'],
          answer: 'A lot of users.',
          previousAnswers: const [],
          configuration: const AiConfiguration(
            provider: AiProvider.groq,
            groqApiKey: 'key',
          ),
        ),
        throwsA(
          isA<AiMentorException>().having(
            (error) => error.message,
            'message',
            contains('invalid format'),
          ),
        ),
      );
    },
  );
}
