/// Data hasil login/daftar yang berhasil.
/// Nanti dari backend biasanya ikut membawa token; field-nya sudah disiapkan.
class AuthSession {
  const AuthSession({
    required this.name,
    this.email,
    this.token,
  });

  final String name;
  final String? email;

  /// Token dari backend (belum dipakai).
  final String? token;
}