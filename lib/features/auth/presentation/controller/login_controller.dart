import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/services/mobile_api_client.dart';
import '../../data/auth_repository.dart';
import '../../domain/entities/auth_session.dart';

/// Hasil proses login: UI tinggal menampilkan [message] dan melihat [success].
class LoginResult {
  const LoginResult(this.message, {this.success = false, this.session});

  final String message;
  final bool success;
  final AuthSession? session;
}

class LoginController extends ChangeNotifier {
  LoginController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool _disposed = false;

  bool isLoading = false;
  bool obscurePassword = true;
  bool rememberMe = false;

  void toggleObscure() {
    obscurePassword = !obscurePassword;
    _notify();
  }

  void setRememberMe(bool value) {
    rememberMe = value;
    _notify();
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi';
    if (value.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    if (isLoading) return const LoginResult('Sedang memproses login.');

    isLoading = true;
    _notify();
    try {
      final session = await _repository.login(
        email: email.trim(),
        password: password,
      );
      if (session == null) {
        return const LoginResult('Sesi gagal disimpan. Silakan coba lagi.');
      }
      return LoginResult(
        'Login berhasil. Selamat datang!',
        success: true,
        session: session,
      );
    } on PlatformException {
      return const LoginResult('Penyimpanan sesi tidak dapat diakses.');
    } on ApiException catch (error) {
      return LoginResult(error.message);
    } on StateError catch (error) {
      return LoginResult(error.message.toString());
    } finally {
      isLoading = false;
      _notify();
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
