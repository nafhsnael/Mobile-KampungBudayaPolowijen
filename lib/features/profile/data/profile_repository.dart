import '../../../core/services/mobile_api_client.dart';
import '../../../core/utils/session_storage.dart';
import '../domain/entities/app_user.dart';

class ProfileRepository {
  ProfileRepository({MobileApiClient? apiClient})
      : _apiClient = apiClient ?? MobileApiClient();

  final MobileApiClient _apiClient;

  Future<bool> isLoggedIn() async =>
      (await SessionStorage.getAccessToken())?.isNotEmpty ?? false;

  Future<AppUser> getProfile() async {
    final token = await _requireToken();
    final data = await _apiClient.getData('profile', accessToken: token);
    if (data['name'] is! String || data['email'] is! String) {
      throw StateError('Format profil dari API tidak sesuai.');
    }
    final user = AppUser(
      name: data['name'] as String,
      email: data['email'] as String,
      avatarUrl: data['photo_url'] is String ? data['photo_url'] as String : null,
    );
    await SessionStorage.updateUserName(user.name);
    return user;
  }

  Future<bool> updateUserName(String name) async {
    final token = await _requireToken();
    final data = await _apiClient.patchData(
      'profile',
      body: {'name': name},
      accessToken: token,
    );
    if (data['name'] is! String) {
      throw StateError('Format respons pembaruan profil tidak sesuai.');
    }
    return SessionStorage.updateUserName(data['name'] as String);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String confirmation,
  }) async {
    final token = await _requireToken();
    await _apiClient.putResult(
      'profile/password',
      body: {
        'currentPassword': currentPassword,
        'password': password,
        'passwordConfirmation': confirmation,
      },
      accessToken: token,
    );
  }

  Future<bool> clearSession() async {
    final token = await _requireToken();
    await _apiClient.postResult('auth/logout', accessToken: token);
    return SessionStorage.clearSession();
  }

  Future<String> _requireToken() async {
    final token = await SessionStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sesi login tidak ditemukan. Silakan login kembali.');
    }
    return token;
  }
}