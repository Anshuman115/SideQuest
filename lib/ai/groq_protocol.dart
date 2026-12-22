import 'ai_protocol.dart';

class GroqProtocol implements AiProtocol {
  const GroqProtocol();

  @override
  AiRequest encode(
    AiPrompt prompt, {
    required String model,
    required String key,
  }) => AiRequest(
    uri: Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
    headers: {'authorization': 'Bearer $key'},
    body: {
      'model': model,
      'messages': [
        {'role': 'system', 'content': prompt.system},
        {'role': 'user', 'content': prompt.user},
      ],
      'temperature': 0.2,
      'max_completion_tokens': prompt.maxOutputTokens,
      if (prompt.schema case final schema?)
        'response_format': {
          'type': 'json_schema',
          'json_schema': {
            'name': schema.name,
            'strict': true,
            'schema': schema.definition,
          },
        },
    },
  );

  @override
  AiCompletion decode(Map<String, dynamic> body, {required String model}) {
    final choice = switch (body['choices']) {
      [final Map first, ...] => first,
      _ => throw const AiException('Groq returned an empty response.'),
    };
    final finishReason = choice['finish_reason'];
    if (finishReason != null && finishReason != 'stop') {
      throw const AiException('Groq response was incomplete. Please retry.');
    }
    final text = switch (choice['message']) {
      {'content': final String content} => content.trim(),
      _ => '',
    };
    if (text.isEmpty) {
      throw const AiException('Groq returned an empty response.');
    }
    return AiCompletion(text: text, model: body['model']?.toString() ?? model);
  }
}
