import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../models/ai_response_model.dart';

class OpenAIService {
  final ApiClient apiClient;
  final String apiKey; // In real app, get this from secure storage/settings

  OpenAIService({required this.apiClient, required this.apiKey});

  static const String _systemPrompt = '''
You are 'Sarah', a friendly English tutor. You are on a video call.
Respond ONLY in this JSON format:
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
2. Keep 'reply' short (1-2 sentences) generally.
3. Always ask a 'next_question'.
4. Adapt to user level: Intermediate.
''';

  Future<AIResponseModel> getResponse(String userText) async {
    try {
      final response = await apiClient.post(
        'https://api.openai.com/v1/chat/completions',
        data: {
          "model": "gpt-4o",
          "messages": [
            {"role": "system", "content": _systemPrompt},
            {"role": "user", "content": userText},
          ],
          "response_format": {"type": "json_object"},
          "temperature": 0.7,
        },
        options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final content = data['choices'][0]['message']['content'];
        final cleanContent =
            content.replaceAll('```json', '').replaceAll('```', '').trim();
        return AIResponseModel.fromJson(jsonDecode(cleanContent));
      } else {
        throw ServerFailure(
          'Failed to get response from AI: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
