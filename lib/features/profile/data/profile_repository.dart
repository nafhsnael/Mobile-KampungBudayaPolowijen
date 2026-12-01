import '../../../core/utils/session_storage.dart';

/// Pintu data profil. Sekarang membungkus SessionStorage (penyimpanan lokal);
/// nanti bisa diganti/ditambah panggilan API backend tanpa mengubah UI.
class ProfileRepository {
  Future<bool> isLoggedIn() => SessionStorage.isLoggedIn();

  Future<String?> getUserName() => SessionStorage.getUserName();

  /// Return true kalau nama berhasil disimpan.
  Future<bool> updateUserName(String name) =>
      SessionStorage.updateUserName(name);

  /// Return true kalau sesi berhasil dihapus.
  Future<bool> clearSession() => SessionStorage.clearSession();
}