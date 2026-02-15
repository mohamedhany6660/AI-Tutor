import 'dart:convert';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../models/ai_response_model.dart';

class GeminiService {
  final ApiClient apiClient;
  final String apiKey;

  GeminiService({required this.apiClient, required this.apiKey});

  static const String _systemPrompt = '''
You are 'Sarah', a friendly English tutor. You are on a video call.
You must response with valid JSON only. Do not wrap in markdown code blocks.
JSON Structure:
{
  "reply": "Your spoken response to the user.",
  "mistake": "Quote the user's error, or null if none.",
  "correction": "The corrected sentence.",
  "explanation": "Brief grammar explanation.",
  "better_sentence": "A native-speaker alternative.",
  "next_question": "A follow-up question to keep conversation going."
}

Rules:
1. NEVER say 'I am an AI'. Act like a human tutor.
2. Keep 'reply' short (1-2 sentences).
3. Always ask a 'next_question'.
4. Adapt to user level: Intermediate.
''';

  Future<AIResponseModel> getResponse(String userText) async {
    try {
      // Gemini 1.5 Flash Endpoint (Free Tier eligible)
      final url =
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey';

      final response = await apiClient.post(
        url,
        data: {
          "contents": [
            {
              "parts": [
                {"text": _systemPrompt},
                {"text": "User said: $userText"},
              ],
            },
          ],
          "generationConfig": {
            "responseMimeType": "application/json", // Force JSON mode
          },
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final content = data['candidates'][0]['content']['parts'][0]['text'];

        // Clean up potential markdown formatting if Gemini adds it despite MIMETYPE
        final cleanContent =
            content.replaceAll('```json', '').replaceAll('```', '').trim();

        return AIResponseModel.fromJson(jsonDecode(cleanContent));
      } else {
        throw ServerFailure('Gemini API Error: ${response.statusCode}');
      }
    } catch (e) {
      print("Gemini API Failed: $e");
      // Fallback Mock for testing if something goes wrong
      await Future.delayed(const Duration(seconds: 1));
      return AIResponseModel(
        reply:
            "I am using the Gemini fallback mode because the connection failed. But I heard you!",
        mistake: null,
        correction: "Connection Error",
        explanation: "Check internet or API Key.",
        betterSentence: "Try again.",
        nextQuestion: "Can you repeat that?",
      );
    }
  }
}
