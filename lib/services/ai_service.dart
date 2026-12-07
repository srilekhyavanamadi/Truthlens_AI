import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_key.dart';

class AIService {
  static const String baseUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent";

  // ================= VERIFY NEWS =================

  Future<String> verifyNews(String news) async {
    return _sendRequest("""
You are an AI fact checker.

Analyze the following news.

Reply in this format:

Verdict: REAL or FAKE

Confidence: XX%

Reason:
- Point 1
- Point 2
- Point 3

Advice:
- Give advice to the user.

News:

$news
""");
  }

  // ================= ANALYZE MESSAGE =================

  Future<String> analyzeMessage(String message) async {
    return _sendRequest("""
You are a cybersecurity expert.

Analyze the following SMS, WhatsApp message or Email.

Tell whether it is SAFE or a SCAM.

Reply in this format:

Verdict: SAFE or SCAM

Confidence: XX%

Reason:
- Point 1
- Point 2
- Point 3

Advice:
- Give advice to the user.

Message:

$message
""");
  }

  // ================= COMMON REQUEST =================

  Future<String> _sendRequest(String prompt) async {
    final url = Uri.parse(
      "$baseUrl?key=${ApiKey.geminiApiKey}",
    );

    for (int attempt = 1; attempt <= 3; attempt++) {
      try {
        final response = await http.post(
          url,
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "contents": [
              {
                "parts": [
                  {"text": prompt}
                ]
              }
            ]
          }),
        );

        print("Attempt: $attempt");
        print("Status: ${response.statusCode}");
        print("Body: ${response.body}");

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          final parts = data["candidates"][0]["content"]["parts"];

          String output = "";

          for (final part in parts) {
            if (part["text"] != null) {
              output += part["text"];
            }
          }

          return output;
        }

        if (response.statusCode == 429) {
          return """
⚠️ Daily API Limit Reached

Please use another API key or wait until the quota resets.
""";
        }

        if (response.statusCode == 503 && attempt < 3) {
          print("Server busy. Retrying...");
          await Future.delayed(Duration(seconds: attempt * 5));
          continue;
        }

        if (response.statusCode == 503) {
          return """
⚠️ AI Server Busy

Please try again after a few moments.
""";
        }

        return "Error ${response.statusCode}\n${response.body}";
      } catch (e) {
        if (attempt == 3) {
          return "Exception:\n$e";
        }

        await Future.delayed(const Duration(seconds: 2));
      }
    }

    return "Unable to contact the AI service.";
  }

  // ================= ANALYZE IMAGE =================

  Future<String> analyzeImage(File imageFile) async {
    final url = Uri.parse(
      "$baseUrl?key=${ApiKey.geminiApiKey}",
    );

    final bytes = await imageFile.readAsBytes();
    final imageBase64 = base64Encode(bytes);

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": """
Analyze this image.

Tell whether it is authentic, manipulated, AI-generated, fake, edited, or suspicious.

Reply in this format:

Verdict:

Confidence:

Reason:

Advice:
"""
                },
                {
                  "inlineData": {
                    "mimeType": "image/jpeg",
                    "data": imageBase64
                  }
                }
              ]
            }
          ]
        }),
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final parts = data["candidates"][0]["content"]["parts"];

        String output = "";

        for (final part in parts) {
          if (part["text"] != null) {
            output += part["text"];
          }
        }

        return output;
      }

      if (response.statusCode == 429) {
        return """
⚠️ Daily API Limit Reached

Please use another API key or wait until the quota resets.
""";
      }

      if (response.statusCode == 503) {
        return """
⚠️ AI Server Busy

Please try again after a few moments.
""";
      }

      return "Error ${response.statusCode}\n${response.body}";
    } catch (e) {
      return "Exception:\n$e";
    }
  }
}