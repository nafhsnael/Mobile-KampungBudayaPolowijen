/// Data hasil login/daftar yang berhasil.
/// Nanti dari backend biasanya ikut membawa token; field-nya sudah disiapkan.
class AuthSession {
  const AuthSession({
    required this.name,
    required this.email,
    required this.token,
  });

  final String name;
  final String email;
  final String token;
}