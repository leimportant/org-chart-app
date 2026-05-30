import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env.dart';

class GeminiService {
  static bool get isAvailable => Env.get('GEMINI_API_KEY').isNotEmpty;

  static Future<String?> analyzeCv(String cvText) async {
    final apiKey = Env.get('GEMINI_API_KEY');
    if (apiKey.isEmpty) return null;

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text': '''Analyze this CV/Resume and provide feedback in this exact JSON format:
{
  "score": <number 0-100>,
  "summary": "<1 sentence overall assessment>",
  "strengths": ["<strength 1>", "<strength 2>", "<strength 3>"],
  "improvements": ["<improvement 1>", "<improvement 2>", "<improvement 3>"],
  "missing_sections": ["<missing section if any>"],
  "keyword_suggestions": ["<keyword 1>", "<keyword 2>", "<keyword 3>"]
}

CV Content:
$cvText'''
            }
          ]
        }
      ]
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
        // Extract JSON from response (might be wrapped in markdown)
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
        return jsonMatch?.group(0);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
