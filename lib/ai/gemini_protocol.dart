import 'ai_protocol.dart';

class GeminiProtocol implements AiProtocol {
  const GeminiProtocol();

  @override
  AiRequest encode(
    AiPrompt prompt, {
    required String model,
    required String key,
  }) => AiRequest(
    uri: Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    ),
    headers: {'x-goog-api-key': key},
    body: {
      'systemInstruction': {
        'parts': [
          {'text': prompt.system},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt.user},
          ],
        },
      ],
      'generationConfig': {
        'maxOutputTokens': prompt.maxOutputTokens,
        if (prompt.schema case final schema?)
          'responseFormat': {
            'text': {
              'mimeType': 'APPLICATION_JSON',
              'schema': schema.definition,
            },
          },
      },
    },
  );

  @override
  String decode(Map<String, dynamic> body) {
    if (body case {'promptFeedback': {'blockReason': _?}}) {
      throw const AiException(
        'Gemini blocked this request. Rephrase it and try again.',
      );
    }
    final candidate = switch (body['candidates']) {
      [final Map first, ...] => first,
      _ => throw const AiException('Gemini returned an empty response.'),
    };
    final finishReason = candidate['finishReason'];
    if (finishReason == 'MAX_TOKENS') {
      throw const AiException('Gemini response was incomplete. Please retry.');
    }
    if (finishReason != null && finishReason != 'STOP') {
      throw const AiException(
        'Gemini stopped the response because of its safety policy.',
      );
    }
    final text = switch (candidate['content']) {
      {'parts': final List parts} =>
        parts
            .whereType<Map>()
            .map((part) => part['text'])
            .whereType<String>()
            .join()
            .trim(),
      _ => '',
    };
    if (text.isEmpty) {
      throw const AiException('Gemini returned an empty response.');
    }
    return text;
  }
}
