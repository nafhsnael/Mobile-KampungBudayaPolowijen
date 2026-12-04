import 'dart:typed_data';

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
    final data = await _apiClient.getData('users/profile', accessToken: token);
    if (data['fullName'] is! String || data['email'] is! String) {
      throw StateError('Format profil dari API tidak sesuai.');
    }
    final user = AppUser(
      name: data['fullName'] as String,
      email: data['email'] as String,
      avatarUrl:
          data['avatarUrl'] is String ? data['avatarUrl'] as String : null,
    );
    await SessionStorage.updateUserName(user.name);
    return user;
  }

  Future<bool> updateUserName(String name) async {
    final token = await _requireToken();
    await _apiClient.putResult(
      'users/profile',
      body: {'fullName': name},
      accessToken: token,
    );
    return SessionStorage.updateUserName(name);
  }

  Future<String> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    final token = await _requireToken();
    final data = await _apiClient.postMultipart(
      'users/me/avatar',
      fieldName: 'avatar',
      fileName: fileName,
      contentType: contentType,
      bytes: bytes,
      accessToken: token,
    );
    final avatarUrl = data['avatarUrl'] ?? data['avatar_url'];
    if (avatarUrl is! String || avatarUrl.isEmpty) {
      throw StateError('URL foto profil dari API tidak sesuai.');
    }
    return avatarUrl;
  }

  Future<void> deleteAvatar() async {
    final token = await _requireToken();
    await _apiClient.deleteData('users/me/avatar', accessToken: token);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String confirmation,
  }) async {
    throw const ApiException(
      'Perubahan password belum tersedia pada backend production.',
      type: ApiErrorType.unsupported,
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
