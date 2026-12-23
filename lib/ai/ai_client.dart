import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'ai_configuration.dart';
import 'ai_protocol.dart';
import 'ai_provider.dart';
import 'gemini_protocol.dart';
import 'openai_protocol.dart';

final aiClientProvider = Provider<AiClient>((ref) => AiClient());

AiProtocol _protocolFor(AiConfiguration configuration) =>
    switch (configuration.provider) {
      AiProvider.gemini => const GeminiProtocol(),
      AiProvider.groq => OpenAiProtocol(
        label: configuration.label,
        endpoint: Uri.https('api.groq.com', '/openai/v1/chat/completions'),
        takesOptions: true,
      ),
      AiProvider.custom => OpenAiProtocol(
        label: configuration.label,
        endpoint:
            chatEndpoint(configuration.account.address) ??
            (throw const AiException(
              'This address cannot be used. It must start with https://. Only '
              'a computer on your own network can use http://.',
            )),
      ),
    };

/// Sends one prompt to the configured provider. Every failure is an
/// [AiException] that is safe to show.
class AiClient {
  AiClient({http.Client? httpClient, Future<void> Function(Duration)? delay})
    : _http = httpClient ?? http.Client(),
      _delay = delay ?? Future<void>.delayed;

  static const _maxAttempts = 3;
  final http.Client _http;
  final Future<void> Function(Duration) _delay;

  Future<String> complete(
    AiConfiguration configuration,
    AiPrompt prompt,
  ) async {
    final AiConfiguration(:label, :account) = configuration;
    if (!configuration.isReady) {
      throw const AiException('Set up an AI provider in Settings first.');
    }
    final protocol = _protocolFor(configuration);
    final response = await _post(
      protocol.encode(prompt, model: account.model, key: account.apiKey),
      label,
    );
    _requireSuccess(response.statusCode, label);
    return protocol.decode(_decodeObject(response.body, label));
  }

  Future<void> testConnection(AiConfiguration configuration) => complete(
    configuration,
    const AiPrompt(
      system: 'You are a connectivity check.',
      user: 'Reply with: SideQuest connection successful',
      // Models that think first count those tokens too.
      maxOutputTokens: 1000,
    ),
  );

  Future<http.Response> _post(AiRequest request, String label) async {
    final unreachable = AiException(
      'Could not reach $label. Check your connection and try again.',
    );
    for (var attempt = 1; ; attempt++) {
      try {
        final response = await _http
            .post(
              request.uri,
              headers: {'content-type': 'application/json', ...request.headers},
              body: jsonEncode(request.body),
            )
            .timeout(const Duration(seconds: 90));
        final status = response.statusCode;
        final transient = status == 408 || status == 429 || status >= 500;
        if (!transient || attempt == _maxAttempts) return response;
      } on TimeoutException {
        // Asking again would make a slow model start over.
        throw AiException('$label took too long to answer. Please retry.');
      } on FormatException {
        throw AiException(
          'The $label key contains a character that is not allowed. '
          'Paste it again in Settings.',
        );
      } on Exception {
        if (attempt == _maxAttempts) throw unreachable;
      }
      final backoff = 300 * (1 << (attempt - 1));
      await _delay(Duration(milliseconds: backoff + Random().nextInt(201)));
    }
  }
}

void _requireSuccess(int status, String label) {
  if (status == 200) return;
  throw AiException(switch (status) {
    401 || 403 => '$label rejected the API key. Check it in Settings.',
    402 => '$label needs credit on your account.',
    404 => '$label did not find this. Check the model and address in Settings.',
    429 => '$label rate limit reached. Wait briefly and retry.',
    400 || 422 => '$label rejected this request. Check the key and the model.',
    _ => '$label is unavailable right now.',
  });
}

Map<String, dynamic> _decodeObject(String source, String label) {
  final invalid = AiException('$label returned an invalid response.');
  try {
    final value = jsonDecode(source);
    return value is Map<String, dynamic> ? value : throw invalid;
  } on FormatException {
    throw invalid;
  }
}
