import 'dart:math';

/// A failure whose message is written for the user.
class AiException implements Exception {
  const AiException(this.message);
  final String message;
}

class JsonSchema {
  const JsonSchema(this.name, this.definition);
  final String name;
  final Map<String, Object?> definition;
}

class AiPrompt {
  const AiPrompt({
    required this.system,
    required this.user,
    required this.maxOutputTokens,
    this.schema,
    this.conversation,
  });

  final String system;
  final String user;
  final int maxOutputTokens;

  /// When set, the reply must be JSON of this shape.
  final JsonSchema? schema;

  /// The same for every prompt of one conversation. Null for a single prompt.
  final String? conversation;
}

String newConversation() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

class AiRequest {
  const AiRequest({
    required this.uri,
    required this.headers,
    required this.body,
  });
  final Uri uri;
  final Map<String, String> headers;
  final Map<String, Object?> body;
}

/// One provider's wire format. Keys, retries and HTTP errors belong to
/// `AiClient`.
abstract interface class AiProtocol {
  AiRequest encode(
    AiPrompt prompt, {
    required String model,
    required String key,
  });

  /// The text of the reply.
  String decode(Map<String, dynamic> body);
}
