import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiService {
  // Update this to your backend URL
  static const String baseUrl =
      'http://10.131.84.135:8080'; // Replace with your actual backend URL

  // For local development, use:
  // static const String baseUrl = 'http://localhost:5000';

  /// Translate text using the /translate-text endpoint
  static Future<Map<String, dynamic>> translateText({
    required String text,
    required String targetLanguage,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/translate-text');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'text': text, 'target_lang': targetLanguage}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Translation failed');
      }
    } catch (e) {
      throw Exception('Failed to translate text: $e');
    }
  }

  /// Translate file (documents/images) using the /translate endpoint
  static Future<Map<String, dynamic>> translateFile({
    required File file,
    required String targetLanguage,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/translate');

      final request = http.MultipartRequest('POST', uri);

      // Add file
      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        file.path,
      );
      request.files.add(multipartFile);

      // Add target language
      request.fields['target_lang'] = targetLanguage;

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return json.decode(responseData);
      } else {
        final errorData = json.decode(responseData);
        throw Exception(errorData['error'] ?? 'File translation failed');
      }
    } catch (e) {
      throw Exception('Failed to translate file: $e');
    }
  }

  /// Download audio file from the server
  static Future<Uint8List> downloadAudio(String audioFilename) async {
    try {
      final uri = Uri.parse('$baseUrl/uploads/$audioFilename');

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception('Failed to download audio: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to download audio: $e');
    }
  }

  /// Health check endpoint
  static Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'healthy';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get audio URL for streaming (alternative to downloading)
  static String getAudioUrl(String audioFilename) {
    return '$baseUrl/uploads/$audioFilename';
  }
}
