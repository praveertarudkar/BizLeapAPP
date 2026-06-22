import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/gemini_config.dart';

abstract class AIService {
  Future<String> generateText(String prompt);
  Future<String> generateImage(String prompt);
  Future<String> analyzeSEO(String url);
}

class MockAIService implements AIService {
  @override
  Future<String> generateText(String prompt) async {
    const localApiUrl = 'http://localhost:3897/v1/chat/completions';
    
    try {
      final response = await http.post(
        Uri.parse(localApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer dummy',
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {"role": "user", "content": prompt}
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['choices'] != null && data['choices'].isNotEmpty) {
           return data['choices'][0]['message']['content'];
        }
      }
      return "Local API Error: \${response.statusCode} - \${response.body}";
    } catch (e) {
      print('Chat API Network Error: \$e');
      return "Network Error connecting to localhost:3897";
    }
  }

  @override
  Future<String> generateImage(String prompt) async {
    // We are now using Pollinations.ai, a rock-solid free image generation API
    // No local python servers or API keys needed!
    try {
      // Add a small delay to simulate network request and show the cool loading spinner
      await Future.delayed(const Duration(seconds: 2));
      
      // Clean up the prompt and encode it for the URL
      final encodedPrompt = Uri.encodeComponent(prompt.trim());
      
      // Generate a random seed so the same prompt gives different images
      final seed = DateTime.now().millisecondsSinceEpoch % 100000;
      
      // Construct the URL. This API instantly returns the generated image!
      final imageUrl = "https://image.pollinations.ai/prompt/$encodedPrompt?width=1024&height=1024&seed=$seed&nologo=true";
      
      return imageUrl;
    } catch (e) {
      print('Image Gen Error: \$e');
      return "https://picsum.photos/seed/\${prompt.length}/800/800";
    }
  }

  @override
  Future<String> analyzeSEO(String url) async {
    await Future.delayed(const Duration(seconds: 1));
    return "Mock SEO Audit for $url:\nScore: 85/100\nKeywords: AI, Marketing, SaaS\nImprovement: Add alt text to images.";
  }
}

final aiServiceProvider = Provider<AIService>((ref) {
  return MockAIService();
});
