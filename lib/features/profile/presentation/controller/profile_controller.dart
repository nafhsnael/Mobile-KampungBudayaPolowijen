import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

  /// Return pesan error kalau gagal, null kalau berhasil.
  Future<String?> loadSession({String? initialUserName}) async {
    try {
      final loggedIn = await _repository.isLoggedIn();
      final name = loggedIn
          ? initialUserName ?? await _repository.getUserName()
          : null;
      isLoggedIn = loggedIn;
      userName = name;
      _notify();
      return null;
    } on PlatformException {
      isLoggedIn = false;
      _notify();
      return 'Status login tidak dapat diperiksa.';
    }
  }

  Future<ProfileActionResult> saveProfile({
    required String name,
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
      return const ProfileActionResult('Pengubahan password belum tersedia.');
    }

    try {
      final saved = await _repository.updateUserName(name.trim());
      if (!saved) {
        return const ProfileActionResult(
          'Profil gagal disimpan. Silakan coba lagi.',
        );
      }
      userName = name.trim();
      _notify();
      return const ProfileActionResult(
        'Profil berhasil disimpan.',
        success: true,
      );
    } on PlatformException {
      return const ProfileActionResult(
        'Penyimpanan profil tidak dapat diakses.',
      );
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