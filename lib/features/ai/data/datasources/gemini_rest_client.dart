import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/repositories/gemini_client.dart';

class GeminiRestClient implements GeminiClient {
  static const modelName = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-4-neon',
  );
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _timeout = Duration(seconds: 25);

  @override
  Future<String> generateContent(String prompt) async {
    if (_apiKey.isEmpty) {
      throw const GeminiClientException('GEMINI_API_KEY belum dikonfigurasi.');
    }

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$modelName:generateContent',
      {'key': _apiKey},
    );
    final http.Response response;
    try {
      response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt},
                  ],
                },
              ],
              'generationConfig': {'responseMimeType': 'application/json'},
            }),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const GeminiClientException(
          'Permintaan Gemini melewati batas waktu.');
    } on SocketException {
      throw const GeminiClientException('Tidak ada koneksi internet.');
    } on http.ClientException {
      throw const GeminiClientException('Tidak dapat terhubung ke Gemini.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GeminiClientException(
          'Gemini mengembalikan HTTP ${response.statusCode}.');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const GeminiClientException('Respons Gemini bukan JSON valid.');
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['candidates'] is! List ||
        (decoded['candidates'] as List).isEmpty) {
      throw const GeminiClientException('Gemini tidak mengembalikan kandidat.');
    }

    final candidate = (decoded['candidates'] as List).first;
    if (candidate is! Map<String, dynamic> ||
        candidate['content'] is! Map<String, dynamic>) {
      throw const GeminiClientException('Format respons Gemini tidak valid.');
    }
    final parts = (candidate['content'] as Map<String, dynamic>)['parts'];
    if (parts is! List) {
      throw const GeminiClientException('Respons Gemini tidak berisi teks.');
    }
    final text = parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'])
        .whereType<String>()
        .join();
    if (text.isEmpty) {
      throw const GeminiClientException('Respons Gemini tidak berisi teks.');
    }
    return text;
  }
}
