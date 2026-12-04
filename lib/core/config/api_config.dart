abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'MOBILE_API_BASE_URL',
    defaultValue:
        'https://back-end-kampung-budaya-polowijen-three.vercel.app/api',
  );
}
