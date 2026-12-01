import '../../../core/utils/session_storage.dart';

/// Pintu data untuk halaman utama (dashboard).
/// Sekarang membaca nama pengguna dari sesi lokal; nanti bisa diganti
/// data profil dari backend.
class DashboardRepository {
  Future<String?> getUserName() => SessionStorage.getUserName();
}