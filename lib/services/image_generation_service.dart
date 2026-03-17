import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ImageGenerationService {
  //  Replace with your own Hugging Face token from https://huggingface.co/settings/tokens
  static const String _apiKey = '';

  static const String _apiUrl =
      'https://router.huggingface.co/hf-inference/models/stabilityai/stable-diffusion-xl-base-1.0';

  /// Sends [prompt] to Stable Diffusion XL and returns raw image bytes.
  static Future<Uint8List> generateImage(String prompt) async {
    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'inputs': prompt,
        'parameters': {
          'width': 512,
          'height': 768,
          'num_inference_steps': 50,
          'guidance_scale': 7.5,
        },
        'options': {'wait_for_model': true},
      }),
    );

    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      debugPrint('Image generation error: ${response.body}');
      throw Exception(
          'Image generation failed with status ${response.statusCode}: ${response.body}');
    }
  }
}