import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  // Masukkan API Key dari Google AI Studio kamu di sini
  static const String apiKey = 'MASUKKAN_API_KEY_KAMU_DI_SINI';

  static Future<String> getRecommendations(String promptQuery) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-3.8-flash',
        apiKey: _apiKey,
      );

      final content = [Content.text(promptQuery)];
      final response = await model.generateContent(content);

      return response.text ?? 'Maaf, AI tidak dapat memberikan respons saat ini.';
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }
}