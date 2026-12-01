import '../../../core/utils/session_storage.dart';
import '../domain/entities/auth_session.dart';

/// Pintu data autentikasi (dipakai bersama oleh login dan register).
/// Sekarang hanya menyimpan sesi lokal; nanti ganti isinya jadi panggilan
/// API backend, lalu ubah JSON balasan jadi [AuthSession].
/// Controller dan UI tidak perlu berubah.
class AuthRepository {
  /// Login. Return [AuthSession] kalau berhasil, null kalau gagal disimpan.
  /// Saat ini password belum diperiksa ke mana pun, dan nama sesi memakai
  /// isi kolom email (sama seperti perilaku sebelumnya).
  Future<AuthSession?> login({
    required String email,
    required String password,
  }) async {
    final saved = await SessionStorage.saveSession(email);
    return saved ? AuthSession(name: email, email: email) : null;
  }

  /// Daftar akun baru. Return [AuthSession] kalau berhasil, null kalau gagal.
  /// Saat ini email dan password belum dikirim ke mana pun; baru nama yang
  /// disimpan sebagai sesi.
  Future<AuthSession?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final saved = await SessionStorage.saveSession(name);
    return saved ? AuthSession(name: name, email: email) : null;
  }
}