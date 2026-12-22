
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'monitoring_gateway.dart';

class DeepSeekAnalysisGateway implements AnalysisGateway {
  DeepSeekAnalysisGateway({
    required this.apiKey,
  });

  final String apiKey;

  static const String _model = 'deepseek-flash';

  static final Uri _endpoint = Uri.parse(
    'https://api.deepseek.com/chat/completions',
  );

  @override
  Future<Payload> send(Payload request) async {
    if (apiKey.trim().isEmpty) {
      throw StateError(
        'DeepSeek API key is missing. '
        'Run the app with --dart-define=DEEPSEEK_API_KEY=...',
      );
    }

    final response = await http
        .post(
          _endpoint,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $apiKey',
          },
          body: jsonEncode({
            'model': _model,
            'messages': [
              {
                'role': 'system',
                'content': '''
You are an informational assistant in an educational smart ring application.
Analyze only the information provided in the user message.
Do not invent measurements, medical history or other facts.
Do not diagnose diseases or prescribe treatment.
Do not interpret missing measurements as proof of a medical emergency.
Provide cautious informational feedback.
Use the language specified in the request.
''',
              },
              {
                'role': 'user',
                'content': jsonEncode(request),
              },
            ],
            'thinking': {
              'type': 'disabled',
            },
            'max_tokens': 1200,
            'stream': false,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final Map<String, dynamic> data;

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid API response');
      }

      data = decoded;
    } on FormatException {
      throw const FormatException(
        'DeepSeek returned invalid JSON',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = data['error'];
      final message = error is Map
          ? error['message']?.toString()
          : null;

      throw Exception(
        'DeepSeek API error ${response.statusCode}: '
        '${message ?? 'Unknown error'}',
      );
    }

    final choices = data['choices'];

    if (choices is! List || choices.isEmpty) {
      throw const FormatException(
        'DeepSeek response does not contain choices',
      );
    }

    final firstChoice = choices.first;

    if (firstChoice is! Map) {
      throw const FormatException(
        'Invalid DeepSeek choice',
      );
    }

    final message = firstChoice['message'];

    if (message is! Map) {
      throw const FormatException(
        'DeepSeek response does not contain a message',
      );
    }

    final content = message['content'];

    if (content is! String || content.trim().isEmpty) {
      throw const FormatException(
        'DeepSeek returned an empty response',
      );
    }

    return {
      'status': 'received',
      'message': content.trim(),
    };
  }
}
