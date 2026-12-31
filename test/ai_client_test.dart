import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sidequest/ai/ai_configuration.dart';
import 'package:sidequest/ai/ai_protocol.dart';
import 'package:sidequest/ai/ai_provider.dart';
import 'package:sidequest/ai/openai_protocol.dart';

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
        model: AiProvider.gemini.models.last.id,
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
      return chatReply('{}');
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
    expect(body['model'], AiProvider.groq.defaultModel);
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

  test('another server gets only what every server accepts', () async {
    late http.Request sent;
    final client = aiClient((request) async {
      sent = request;
      return chatReply('<think>Hmm.</think>\n{}');
    });

    final reply = await client.complete(
      configured(
        AiProvider.custom,
        apiKey: '',
        model: 'llama3.2',
        address: 'http://192.168.1.5:11434/v1/',
      ),
      _prompt,
    );

    expect(reply, '{}');
    expect(sent.url.toString(), 'http://192.168.1.5:11434/v1/chat/completions');
    expect(sent.headers, isNot(contains('authorization')));
    expect(sent.headers['x-session-id'], matches(r'^[0-9a-f]{32}$'));
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body.keys, ['model', 'messages']);
    expect(body['model'], 'llama3.2');
    expect(
      body['messages'][0]['content'],
      allOf(startsWith('Be brief.'), endsWith('{"type":"object"}')),
    );
  });

  test('the models of another server are listed with its key', () async {
    late http.Request sent;
    final client = aiClient((request) async {
      sent = request;
      return http.Response(
        '{"data": [{"id": "b/two"}, {"id": "a/one"}, {"name": "no id"}]}',
        200,
      );
    });

    final models = await client.models(
      configured(
        AiProvider.custom,
        apiKey: 'sk-bf-1',
        address: 'https://gateway.example/v1/chat/completions',
      ),
    );

    expect(models, ['a/one', 'b/two']);
    expect(sent.method, 'GET');
    expect(sent.url.toString(), 'https://gateway.example/v1/models');
    expect(sent.headers['authorization'], 'Bearer sk-bf-1');
  });

  for (final (:status, :body, :message) in [
    (
      status: 401,
      body: '{"error": {"message": "virtual key is required"}}',
      message:
          'gateway.example rejected the API key. '
          'It said: "virtual key is required"',
    ),
    (status: 404, body: '', message: 'It often ends in /v1.'),
    (status: 200, body: '<html>', message: 'invalid response'),
    (status: 200, body: '{"ok": true}', message: 'invalid response'),
  ]) {
    test('a list of models that fails with $status says "$message"', () async {
      await expectLater(
        aiClient((_) async => http.Response(body, status)).models(
          configured(AiProvider.custom, address: 'https://gateway.example/v1'),
        ),
        _fails(message),
      );
    });
  }

  for (final (address, endpoint) in [
    ('https://api.x.ai/v1', 'https://api.x.ai/v1/chat/completions'),
    ('api.deepseek.com', 'https://api.deepseek.com/chat/completions'),
    (
      ' https://api.openai.com/v1/chat/completions ',
      'https://api.openai.com/v1/chat/completions',
    ),
    ('http://10.0.2.2:8080', 'http://10.0.2.2:8080/chat/completions'),
    ('http://studio.local/v1', 'http://studio.local/v1/chat/completions'),
    ('http://api.openai.com/v1', null),
    ('http://10.evil.com/v1', null),
    ('http://172.32.0.1/v1', null),
    ('ftp://192.168.1.5', null),
    ('not an address', null),
    ('https://', null),
  ]) {
    test('the address "$address" leads to $endpoint', () {
      expect(chatEndpoint(address)?.toString(), endpoint);
    });
  }

  test('a key is never sent to an address that cannot be used', () async {
    final client = aiClient((_) async => fail('sent a request'));

    await expectLater(
      client.testConnection(
        configured(
          AiProvider.custom,
          model: 'gpt',
          address: 'http://api.openai.com/v1',
        ),
      ),
      _fails('must start with https://'),
    );
  });

  test('nothing is sent without a key', () async {
    final client = aiClient((_) async => fail('sent a request'));

    await expectLater(
      client.testConnection(const AiConfiguration()),
      _fails('Set up an AI provider'),
    );
  });

  test('a brief outage is retried until it clears', () async {
    var attempts = 0;
    final client = aiClient((_) async {
      attempts++;
      if (attempts == 1) throw http.ClientException('offline');
      return attempts == 2 ? http.Response('', 503) : chatReply('Hello.');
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
      name: 'a refused request, in the words of the server,',
      respond: () => http.Response(
        '{"error": {"message": "Missing session ID.", "code": "x"}}',
        400,
      ),
      attempts: 1,
      message: 'Groq refused the request. It said: "Missing session ID."',
    ),
    (
      name: 'a refused request without a reason',
      respond: () => http.Response('<html>', 400),
      attempts: 1,
      message: 'Groq refused the request.',
    ),
    (
      name: 'a model that does not exist',
      respond: () => http.Response('{}', 404),
      attempts: 1,
      message: 'Check the model',
    ),
    (
      name: 'a slow model',
      respond: () => throw TimeoutException('slow'),
      attempts: 1,
      message: 'took too long',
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
      respond: () => chatReply('Half an', finishReason: 'length'),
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
