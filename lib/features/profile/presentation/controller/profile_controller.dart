import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/services/mobile_api_client.dart';
import '../../data/profile_repository.dart';

/// Hasil sebuah aksi: UI tinggal menampilkan [message] dan melihat [success].
class ProfileActionResult {
  const ProfileActionResult(this.message, {this.success = false});

  final String message;
  final bool success;
}

class ProfileController extends ChangeNotifier {
  ProfileController({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  final ProfileRepository _repository;
  bool _disposed = false;

  /// null = masih memeriksa sesi.
  bool? isLoggedIn;

  /// Nama dari sesi (null kalau belum login / tidak ada).
  String? userName;
  String? userEmail;
  String? avatarUrl;
  bool isAvatarLoading = false;

  /// Return pesan error kalau gagal, null kalau berhasil.
  Future<String?> loadSession({String? initialUserName}) async {
    try {
      final loggedIn = await _repository.isLoggedIn();
      isLoggedIn = loggedIn;
      if (!loggedIn) {
        userName = null;
        userEmail = null;
        avatarUrl = null;
        _notify();
        return null;
      }
      try {
        final profile = await _repository.getProfile();
        userName = profile.name;
        userEmail = profile.email;
        avatarUrl = profile.avatarUrl;
      } on StateError catch (error) {
        userName = initialUserName;
        userEmail = null;
        avatarUrl = null;
        _notify();
        return error.message.toString();
      } on ApiException catch (error) {
        userName = initialUserName;
        userEmail = null;
        avatarUrl = null;
        _notify();
        return error.message;
      }
      _notify();
      return null;
    } on PlatformException {
      isLoggedIn = false;
      _notify();
      return 'Status login tidak dapat diperiksa.';
    }
  }

  Future<ProfileActionResult> uploadAvatar({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    if (isAvatarLoading) {
      return const ProfileActionResult('Upload foto sedang berlangsung.');
    }
    isAvatarLoading = true;
    _notify();
    try {
      avatarUrl = await _repository.uploadAvatar(
        bytes: bytes,
        fileName: fileName,
        contentType: contentType,
      );
      _notify();
      return const ProfileActionResult(
        'Foto profil berhasil diperbarui.',
        success: true,
      );
    } on PlatformException {
      return const ProfileActionResult('Penyimpanan foto tidak dapat diakses.');
    } on StateError catch (error) {
      return ProfileActionResult(error.message.toString());
    } on ApiException catch (error) {
      return ProfileActionResult(error.message);
    } finally {
      isAvatarLoading = false;
      _notify();
    }
  }

  Future<ProfileActionResult> deleteAvatar() async {
    if (isAvatarLoading) {
      return const ProfileActionResult('Upload foto sedang berlangsung.');
    }
    isAvatarLoading = true;
    _notify();
    try {
      await _repository.deleteAvatar();
      avatarUrl = null;
      _notify();
      return const ProfileActionResult('Foto profil berhasil dihapus.',
          success: true);
    } on PlatformException {
      return const ProfileActionResult('Penyimpanan foto tidak dapat diakses.');
    } on StateError catch (error) {
      return ProfileActionResult(error.message.toString());
    } on ApiException catch (error) {
      return ProfileActionResult(error.message);
    } finally {
      isAvatarLoading = false;
      _notify();
    }
  }

  Future<ProfileActionResult> saveProfile({
    required String name,
    required String currentPassword,
    required String password,
    required String confirmation,
  }) async {
    if (name.trim().isEmpty) {
      return const ProfileActionResult('Nama lengkap wajib diisi.');
    }

    if (password.isNotEmpty || confirmation.isNotEmpty) {
      if (password.length < 6) {
        return const ProfileActionResult('Password minimal 6 karakter.');
      }
      if (password != confirmation) {
        return const ProfileActionResult('Konfirmasi password tidak cocok.');
      }
      if (currentPassword.isEmpty) {
        return const ProfileActionResult('Password saat ini wajib diisi.');
      }
    }

    try {
      final saved = await _repository.updateUserName(name.trim());
      if (!saved) {
        return const ProfileActionResult(
          'Profil gagal disimpan. Silakan coba lagi.',
        );
      }
      userName = name.trim();
      if (password.isNotEmpty || confirmation.isNotEmpty) {
        await _repository.changePassword(
          currentPassword: currentPassword,
          password: password,
          confirmation: confirmation,
        );
      }
      _notify();
      return const ProfileActionResult(
        'Profil berhasil disimpan.',
        success: true,
      );
    } on PlatformException {
      return const ProfileActionResult(
        'Penyimpanan profil tidak dapat diakses.',
      );
    } on StateError catch (error) {
      return ProfileActionResult(error.message.toString());
    } on ApiException catch (error) {
      return ProfileActionResult(error.message);
    }
  }

  Future<ProfileActionResult> logout() async {
    try {
      final cleared = await _repository.clearSession();
      if (!cleared) {
        return const ProfileActionResult(
          'Sesi gagal dihapus. Silakan coba lagi.',
        );
      }
      return const ProfileActionResult('Berhasil logout.', success: true);
    } on PlatformException {
      return const ProfileActionResult(
        'Penyimpanan sesi tidak dapat diakses.',
      );
    } on StateError catch (error) {
      return ProfileActionResult(error.message.toString());
    } on ApiException catch (error) {
      return ProfileActionResult(error.message);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
