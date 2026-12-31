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
            (throw _unusableAddress),
      ),
    };

const _unusableAddress = AiException(
  'This address cannot be used. It must start with https://. Only a computer '
  'on your own network can use http://.',
);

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
    final request = protocol.encode(
      prompt,
      model: account.model,
      key: account.apiKey,
    );
    final response = await _send(
      () => _http.post(
        request.uri,
        headers: {'content-type': 'application/json', ...request.headers},
        body: jsonEncode(request.body),
      ),
      label,
      patience: const Duration(seconds: 90),
    );
    _requireSuccess(response, label);
    return switch (_decode(response.body, label)) {
      final Map<String, dynamic> body => protocol.decode(body),
      _ => throw _invalid(label),
    };
  }

  /// The names of the models the server of [AiProvider.custom] offers, sorted.
  Future<List<String>> models(AiConfiguration configuration) async {
    final AiConfiguration(:label, :account) = configuration;
    final endpoint =
        modelsEndpoint(account.address) ?? (throw _unusableAddress);
    final response = await _send(
      () => _http.get(endpoint, headers: bearer(account.apiKey)),
      label,
      patience: const Duration(seconds: 30),
    );
    if (response.statusCode == 404 || response.statusCode == 405) {
      throw AiException(
        '$label has no list of models at this address. Check the address. '
        'It often ends in /v1.',
      );
    }
    _requireSuccess(response, label);
    final entries = switch (_decode(response.body, label)) {
      {'data': final List<Object?> data} => data,
      final List<Object?> data => data,
      _ => throw _invalid(label),
    };
    return {
      for (final entry in entries)
        if (entry case {'id': final String id}) id,
    }.toList()..sort();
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

  Future<http.Response> _send(
    Future<http.Response> Function() request,
    String label, {
    required Duration patience,
  }) async {
    final unreachable = AiException(
      'Could not reach $label. Check your connection and try again.',
    );
    for (var attempt = 1; ; attempt++) {
      try {
        final response = await request().timeout(patience);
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

/// The server knows best what went wrong, so its own words are passed on.
void _requireSuccess(http.Response response, String label) {
  final status = response.statusCode;
  if (status == 200) return;
  final problem = switch (status) {
    401 => '$label rejected the API key.',
    402 => '$label needs credit on your account.',
    403 => '$label does not allow this with your API key.',
    404 => '$label did not find this. Check the model and the address.',
    429 => '$label rate limit reached. Wait briefly and retry.',
    >= 500 => '$label is unavailable right now.',
    _ => '$label refused the request.',
  };
  final reason = _reason(response.body);
  throw AiException(reason == null ? problem : '$problem It said: "$reason"');
}

String? _reason(String body) {
  final Object? json;
  try {
    json = jsonDecode(body);
  } on FormatException {
    return null;
  }
  final reason = switch (json) {
    {'error': {'message': final String message}} => message,
    {'error': final String message} => message,
    {'message': final String message} => message,
    _ => '',
  }.trim();
  if (reason.isEmpty) return null;
  return reason.length > 300 ? '${reason.substring(0, 300)}...' : reason;
}

AiException _invalid(String label) =>
    AiException('$label returned an invalid response.');

Object? _decode(String source, String label) {
  try {
    return jsonDecode(source);
  } on FormatException {
    throw _invalid(label);
  }
}
