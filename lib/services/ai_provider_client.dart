import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../domain/ai_models.dart';

class AiMentorException implements Exception {
  const AiMentorException(this.message);
  final String message;
}

class AiCompletion {
  const AiCompletion({required this.text, required this.model});
  final String text;
  final String model;
}

abstract interface class AiProviderClient {
  AiProvider get provider;

  Future<AiCompletion> complete({
    required String apiKey,
    required String model,
    required String systemPrompt,
    required String userPrompt,
    Map<String, dynamic>? jsonSchema,
    int maxOutputTokens = 1200,
  });
}

typedef RetryDelay = Future<void> Function(Duration duration);

Future<void> _defaultDelay(Duration duration) => Future.delayed(duration);

class GeminiAiClient implements AiProviderClient {
  GeminiAiClient({http.Client? client, RetryDelay? retryDelay})
    : _client = client ?? http.Client(),
      _retryDelay = retryDelay ?? _defaultDelay;

  final http.Client _client;
  final RetryDelay _retryDelay;

  @override
  AiProvider get provider => AiProvider.gemini;

  @override
  Future<AiCompletion> complete({
    required String apiKey,
    required String model,
    required String systemPrompt,
    required String userPrompt,
    Map<String, dynamic>? jsonSchema,
    int maxOutputTokens = 1200,
  }) async {
    _requireKey(apiKey, provider);
    _requireModel(model, provider);
    final generationConfig = <String, dynamic>{
      'maxOutputTokens': maxOutputTokens,
      if (jsonSchema != null)
        'responseFormat': {
          'text': {'mimeType': 'application/json', 'schema': jsonSchema},
        },
    };
    final response = await _postWithRetry(
      client: _client,
      retryDelay: _retryDelay,
      provider: provider,
      uri: Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
      ),
      headers: {
        'content-type': 'application/json',
        'x-goog-api-key': apiKey.trim(),
      },
      body: jsonEncode({
        'systemInstruction': {
          'parts': [
            {'text': systemPrompt},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': userPrompt},
            ],
          },
        ],
        'generationConfig': generationConfig,
      }),
    );
    _validateStatus(response, provider);

    final body = _decodeObject(response.body, provider);
    final promptFeedback = body['promptFeedback'];
    if (promptFeedback is Map && promptFeedback['blockReason'] != null) {
      throw const AiMentorException(
        'Gemini blocked this request. Rephrase it and try again.',
      );
    }
    final candidates = body['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const AiMentorException('Gemini returned an empty response.');
    }
    final candidate = candidates.first;
    if (candidate is! Map) {
      throw const AiMentorException('Gemini returned an invalid response.');
    }
    final finishReason = candidate['finishReason']?.toString();
    if (finishReason != null && finishReason != 'STOP') {
      final message = finishReason == 'MAX_TOKENS'
          ? 'Gemini response was incomplete. Please retry.'
          : 'Gemini stopped the response because of its safety policy.';
      throw AiMentorException(message);
    }
    final content = candidate['content'];
    final parts = content is Map ? content['parts'] : null;
    if (parts is! List) {
      throw const AiMentorException('Gemini returned an empty response.');
    }
    final text = parts
        .whereType<Map>()
        .map((part) => part['text'])
        .whereType<String>()
        .join()
        .trim();
    if (text.isEmpty) {
      throw const AiMentorException('Gemini returned an empty response.');
    }
    return AiCompletion(
      text: text,
      model: body['modelVersion']?.toString() ?? model,
    );
  }
}

class GroqAiClient implements AiProviderClient {
  GroqAiClient({http.Client? client, RetryDelay? retryDelay})
    : _client = client ?? http.Client(),
      _retryDelay = retryDelay ?? _defaultDelay;

  final http.Client _client;
  final RetryDelay _retryDelay;

  @override
  AiProvider get provider => AiProvider.groq;

  @override
  Future<AiCompletion> complete({
    required String apiKey,
    required String model,
    required String systemPrompt,
    required String userPrompt,
    Map<String, dynamic>? jsonSchema,
    int maxOutputTokens = 1200,
  }) async {
    _requireKey(apiKey, provider);
    _requireModel(model, provider);
    final response = await _postWithRetry(
      client: _client,
      retryDelay: _retryDelay,
      provider: provider,
      uri: Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      headers: {
        'content-type': 'application/json',
        'authorization': 'Bearer ${apiKey.trim()}',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userPrompt},
        ],
        'temperature': 0.2,
        'max_completion_tokens': maxOutputTokens,
        if (jsonSchema != null)
          'response_format': {
            'type': 'json_schema',
            'json_schema': {
              'name': 'interview_feedback',
              'strict': true,
              'schema': jsonSchema,
            },
          },
      }),
    );
    _validateStatus(response, provider);

    final body = _decodeObject(response.body, provider);
    final choices = body['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      throw const AiMentorException('Groq returned an empty response.');
    }
    final choice = choices.first as Map;
    final finishReason = choice['finish_reason']?.toString();
    if (finishReason != null && finishReason != 'stop') {
      throw const AiMentorException(
        'Groq response was incomplete. Please retry.',
      );
    }
    final message = choice['message'];
    final text = message is Map ? message['content']?.toString().trim() : null;
    if (text == null || text.isEmpty) {
      throw const AiMentorException('Groq returned an empty response.');
    }
    return AiCompletion(text: text, model: body['model']?.toString() ?? model);
  }
}

void _requireKey(String apiKey, AiProvider provider) {
  if (apiKey.trim().isEmpty) {
    throw AiMentorException(
      'Add your ${provider.label} API key in Settings first.',
    );
  }
}

void _requireModel(String model, AiProvider provider) {
  if (!AiModelCatalog.supports(provider, model)) {
    throw AiMentorException(
      'The selected ${provider.label} model is unsupported. Choose another '
      'model in Settings.',
    );
  }
}

Future<http.Response> _postWithRetry({
  required http.Client client,
  required RetryDelay retryDelay,
  required AiProvider provider,
  required Uri uri,
  required Map<String, String> headers,
  required String body,
}) async {
  Object? lastNetworkError;
  for (var attempt = 0; attempt < 3; attempt++) {
    try {
      final response = await client
          .post(uri, headers: headers, body: body)
          .timeout(const Duration(seconds: 30));
      final transient =
          response.statusCode == 408 ||
          response.statusCode == 429 ||
          response.statusCode >= 500;
      if (!transient || attempt == 2) return response;
    } on TimeoutException catch (error) {
      lastNetworkError = error;
      if (attempt == 2) break;
    } on http.ClientException catch (error) {
      lastNetworkError = error;
      if (attempt == 2) break;
    }
    final base = 300 * (1 << attempt);
    await retryDelay(Duration(milliseconds: base + Random().nextInt(201)));
  }
  if (lastNetworkError != null) {
    throw AiMentorException(
      'Could not reach ${provider.label}. Check your connection and try again.',
    );
  }
  throw AiMentorException('${provider.label} is unavailable right now.');
}

void _validateStatus(http.Response response, AiProvider provider) {
  if (response.statusCode == 200) return;
  if (response.statusCode == 401 || response.statusCode == 403) {
    throw AiMentorException(
      '${provider.label} rejected the API key. Check it in Settings.',
    );
  }
  if (response.statusCode == 429) {
    throw AiMentorException(
      '${provider.label} rate limit reached. Wait briefly and retry.',
    );
  }
  if (response.statusCode == 400) {
    throw AiMentorException(
      '${provider.label} rejected this request. Check the key or retry.',
    );
  }
  throw AiMentorException('${provider.label} is unavailable right now.');
}

Map<String, dynamic> _decodeObject(String source, AiProvider provider) {
  try {
    final value = jsonDecode(source);
    if (value is Map<String, dynamic>) return value;
  } on FormatException {
    // Converted to a safe user-facing error below.
  }
  throw AiMentorException('${provider.label} returned an invalid response.');
}
