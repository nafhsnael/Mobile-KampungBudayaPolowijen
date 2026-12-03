abstract interface class GeminiClient {
  Future<String> generateContent(String prompt);
}

class GeminiClientException implements Exception {
  const GeminiClientException(this.message);

  final String message;
}
