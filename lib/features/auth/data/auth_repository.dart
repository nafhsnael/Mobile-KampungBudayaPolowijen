import '../../../core/services/mobile_api_client.dart';
import '../../../core/utils/session_storage.dart';
import '../domain/entities/auth_session.dart';

class AuthRepository {
  AuthRepository({MobileApiClient? apiClient})
      : _apiClient = apiClient ?? MobileApiClient();

  final MobileApiClient _apiClient;

  Future<AuthSession?> login({
    required String email,
    required String password,
  }) async {
    final data = await _apiClient.postData(
      'auth/login',
      body: {'email': email, 'password': password},
    );
    return _saveSession(data);
  }

  Future<AuthSession?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _apiClient.postData(
      'auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'passwordConfirmation': password,
      },
    );
    final data = await _apiClient.postData(
      'auth/login',
      body: {'email': email, 'password': password},
    );
    return _saveSession(data);
  }

  Future<AuthSession?> _saveSession(Map<String, dynamic> data) async {
    final user = data['user'];
    final token = data['access_token'];
    if (user is! Map ||
        user['name'] is! String ||
        user['email'] is! String ||
        token is! String ||
        token.isEmpty) {
      throw StateError('Format data autentikasi dari API tidak sesuai.');
    }

    final name = user['name'] as String;
    final email = user['email'] as String;
    final saved = await SessionStorage.saveSession(
      name,
      email: email,
      accessToken: token,
    );
    return saved ? AuthSession(name: name, email: email, token: token) : null;
  }
}
