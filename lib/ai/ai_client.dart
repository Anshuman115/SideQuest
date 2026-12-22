import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'ai_configuration.dart';
import 'ai_protocol.dart';
import 'ai_provider.dart';
import 'gemini_protocol.dart';
import 'groq_protocol.dart';

final aiClientProvider = Provider<AiClient>((ref) => AiClient());

AiProtocol _protocolFor(AiProvider provider) => switch (provider) {
  AiProvider.gemini => const GeminiProtocol(),
  AiProvider.groq => const GroqProtocol(),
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
    final label = configuration.provider.label;
    if (!configuration.hasKey) {
      throw AiException('Add your $label API key in Settings first.');
    }
    final protocol = _protocolFor(configuration.provider);
    final response = await _post(
      protocol.encode(
        prompt,
        model: configuration.model.id,
        key: configuration.apiKey,
      ),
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
            .timeout(const Duration(seconds: 30));
        final status = response.statusCode;
        final transient = status == 408 || status == 429 || status >= 500;
        if (!transient || attempt == _maxAttempts) return response;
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
    429 => '$label rate limit reached. Wait briefly and retry.',
    400 => '$label rejected this request. Check the key or retry.',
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
