import 'dart:convert';

import 'ai_protocol.dart';

/// The chat format that OpenAI started and most other services copied.
class OpenAiProtocol implements AiProtocol {
  const OpenAiProtocol({
    required this.label,
    required this.endpoint,
    this.takesOptions = false,
  });

  final String label;
  final Uri endpoint;

  /// Whether the server is known to accept a token limit, a temperature and a
  /// reply schema. Servers disagree on these, and some refuse a request over
  /// one they do not know. Without them the schema goes into the prompt.
  final bool takesOptions;

  @override
  AiRequest encode(
    AiPrompt prompt, {
    required String model,
    required String key,
  }) {
    final schema = prompt.schema;
    return AiRequest(
      uri: endpoint,
      headers: {
        ...bearer(key),
        // Command Code refuses a chat without one, also behind a gateway.
        if (!takesOptions)
          'x-session-id': prompt.conversation ?? newConversation(),
      },
      body: {
        'model': model,
        'messages': [
          {
            'role': 'system',
            'content': schema == null || takesOptions
                ? prompt.system
                : '${prompt.system}\n\nReply with JSON only, in the shape of '
                      'this JSON schema:\n${jsonEncode(schema.definition)}',
          },
          {'role': 'user', 'content': prompt.user},
        ],
        if (takesOptions) ...{
          'temperature': 0.2,
          'max_completion_tokens': prompt.maxOutputTokens,
          if (schema != null)
            'response_format': {
              'type': 'json_schema',
              'json_schema': {
                'name': schema.name,
                'strict': true,
                'schema': schema.definition,
              },
            },
        },
      },
    );
  }

  /// Some servers send the model's thinking at the start of the reply.
  static final _thinking = RegExp(r'^\s*<think>.*?</think>', dotAll: true);

  @override
  String decode(Map<String, dynamic> body) {
    final choice = switch (body['choices']) {
      [final Map first, ...] => first,
      _ => throw AiException('$label returned an empty response.'),
    };
    if (choice['finish_reason'] case 'length' || 'content_filter') {
      throw AiException('$label response was incomplete. Please retry.');
    }
    final text = switch (choice['message']) {
      {'content': final String content} =>
        content.replaceFirst(_thinking, '').trim(),
      _ => '',
    };
    if (text.isEmpty) {
      throw AiException('$label returned an empty response.');
    }
    return text;
  }
}

Map<String, String> bearer(String key) => {
  if (key.isNotEmpty) 'authorization': 'Bearer $key',
};

const _chatPath = '/chat/completions';

/// Where the server at [address] lists its models, or null when the address
/// cannot be used.
Uri? modelsEndpoint(String address) {
  final chat = chatEndpoint(address);
  return chat?.replace(
    path:
        '${chat.path.substring(0, chat.path.length - _chatPath.length)}'
        '/models',
  );
}

/// Where to send a chat for the [address] a person typed, or null when it
/// cannot be used. Plain http would show the key to everyone on the way, so it
/// is only for a computer on the same network.
Uri? chatEndpoint(String address) {
  final typed = address.trim();
  final uri = Uri.tryParse(typed.contains('://') ? typed : 'https://$typed');
  // A space or another stray character arrives here percent-encoded.
  if (uri == null || uri.host.isEmpty || uri.host.contains('%')) return null;
  final isSafe =
      uri.isScheme('https') ||
      uri.isScheme('http') && _nearby.hasMatch(uri.host);
  if (!isSafe) return null;
  final base = uri.path.replaceFirst(RegExp(r'/+$'), '');
  return uri.replace(path: base.endsWith(_chatPath) ? base : '$base$_chatPath');
}

/// Names without a dot, `.local` names and private addresses.
final _nearby = RegExp(
  r'^([^.:]+|.+\.local|(127|10)(\.\d{1,3}){3}|192\.168(\.\d{1,3}){2}|'
  r'172\.(1[6-9]|2\d|3[01])(\.\d{1,3}){2}|'
  r'100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])(\.\d{1,3}){2})$',
);
