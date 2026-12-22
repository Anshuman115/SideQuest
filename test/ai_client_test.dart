import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_protocol.dart';
import 'package:sidequest/ai/ai_provider.dart';

import 'support.dart';

const _prompt = AiPrompt(
  system: 'Be brief.',
  user: 'Why?',
  maxOutputTokens: 900,
  schema: JsonSchema('answer', {'type': 'object'}),
);

Matcher _fails(String message) => throwsA(
  isA<AiException>().having(
    (error) => error.message,
    'message',
    contains(message),
  ),
);

void main() {
  test('Gemini receives the key, model, limit and schema', () async {
    late http.Request sent;
    final client = aiClient((request) async {
      sent = request;
      return geminiReply('Use an idempotency key.');
    });

    final reply = await client.complete(
      configured(
        AiProvider.gemini,
        apiKey: 'gemini-secret',
        model: AiProvider.gemini.models.last,
      ),
      _prompt,
    );

    expect(reply, 'Use an idempotency key.');
    expect(
      sent.url.toString(),
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '${AiProvider.gemini.models.last.id}:generateContent',
    );
    expect(sent.headers['x-goog-api-key'], 'gemini-secret');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['systemInstruction']['parts'][0]['text'], 'Be brief.');
    expect(body['contents'][0]['parts'][0]['text'], 'Why?');
    expect(body['generationConfig'], {
      'maxOutputTokens': 900,
      'responseFormat': {
        'text': {
          'mimeType': 'APPLICATION_JSON',
          'schema': {'type': 'object'},
        },
      },
    });
  });

  test('Groq receives the key, model, limit and strict schema', () async {
    late http.Request sent;
    final client = aiClient((request) async {
      sent = request;
      return groqReply('{}');
    });

    await client.complete(
      configured(AiProvider.groq, apiKey: 'groq-secret'),
      _prompt,
    );

    expect(
      sent.url.toString(),
      'https://api.groq.com/openai/v1/chat/completions',
    );
    expect(sent.headers['authorization'], 'Bearer groq-secret');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['model'], AiProvider.groq.defaultModel.id);
    expect(body['max_completion_tokens'], 900);
    expect(body['messages'], [
      {'role': 'system', 'content': 'Be brief.'},
      {'role': 'user', 'content': 'Why?'},
    ]);
    expect(body['response_format'], {
      'type': 'json_schema',
      'json_schema': {
        'name': 'answer',
        'strict': true,
        'schema': {'type': 'object'},
      },
    });
  });

  test('nothing is sent without a key', () async {
    final client = aiClient((_) async => fail('sent a request'));

    await expectLater(
      client.testConnection(const AiConfiguration()),
      _fails('Add your Gemini API key'),
    );
  });

  test('a brief outage is retried until it clears', () async {
    var attempts = 0;
    final client = aiClient((_) async {
      attempts++;
      if (attempts == 1) throw http.ClientException('offline');
      return attempts == 2 ? http.Response('', 503) : groqReply('Hello.');
    });

    final reply = await client.complete(configured(AiProvider.groq), _prompt);

    expect(reply, 'Hello.');
  });

  for (final (:name, :respond, :attempts, :message) in [
    (
      name: 'a rejected key',
      respond: () => http.Response('{}', 401),
      attempts: 1,
      message: 'rejected the API key',
    ),
    (
      name: 'a lasting rate limit',
      respond: () => http.Response('{}', 429),
      attempts: 3,
      message: 'rate limit reached',
    ),
    (
      name: 'a lost connection',
      respond: () => throw http.ClientException('offline'),
      attempts: 3,
      message: 'Could not reach Groq',
    ),
    (
      name: 'a certificate that is not trusted',
      respond: () => throw const HandshakeException('untrusted'),
      attempts: 3,
      message: 'Could not reach Groq',
    ),
    (
      name: 'a key that cannot be sent',
      respond: () => throw const FormatException('Invalid HTTP header'),
      attempts: 1,
      message: 'not allowed',
    ),
    (
      name: 'a reply that is not JSON',
      respond: () => http.Response('<html>', 200),
      attempts: 1,
      message: 'invalid response',
    ),
    (
      name: 'a reply with no choices',
      respond: () => http.Response('{}', 200),
      attempts: 1,
      message: 'empty response',
    ),
    (
      name: 'a reply cut off by the token limit',
      respond: () => groqReply('Half an', finishReason: 'length'),
      attempts: 1,
      message: 'incomplete',
    ),
  ]) {
    test('$name is reported after $attempts attempts', () async {
      var made = 0;
      final client = aiClient((_) async {
        made++;
        return respond();
      });

      await expectLater(
        client.testConnection(configured(AiProvider.groq)),
        _fails(message),
      );
      expect(made, attempts);
    });
  }

  for (final (:name, :response, :message) in [
    (
      name: 'a blocked prompt',
      response: http.Response(
        '{"promptFeedback": {"blockReason": "SAFETY"}}',
        200,
      ),
      message: 'blocked this request',
    ),
    (
      name: 'a reply stopped for safety',
      response: geminiReply('Half', finishReason: 'SAFETY'),
      message: 'safety policy',
    ),
    (
      name: 'a reply cut off by the token limit',
      response: geminiReply('Half', finishReason: 'MAX_TOKENS'),
      message: 'incomplete',
    ),
    (
      name: 'a blank reply',
      response: geminiReply('  '),
      message: 'empty response',
    ),
  ]) {
    test('Gemini: $name is reported', () async {
      await expectLater(
        aiClient(
          (_) async => response,
        ).testConnection(configured(AiProvider.gemini)),
        _fails(message),
      );
    });
  }
}
