import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class TravelAiService {
  static final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash',
    generationConfig: GenerationConfig(temperature: 0.7),
  );

  /// Sends [prompt] to Gemini via Firebase AI and returns the raw text response.
  static Future<String> generateRecommendations(String prompt) async {
    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '';
    debugPrint('AI Response: $text');
    return text;
  }
}
