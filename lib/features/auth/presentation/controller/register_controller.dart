import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/services/mobile_api_client.dart';
import '../../data/auth_repository.dart';
import '../../domain/entities/auth_session.dart';

/// Hasil proses daftar: UI tinggal menampilkan [message] dan melihat [success].
class RegisterResult {
  const RegisterResult(this.message, {this.success = false, this.session});

  final String message;
  final bool success;
  final AuthSession? session;
}

class RegisterController extends ChangeNotifier {
  RegisterController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool _disposed = false;

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmation = true;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  void toggleObscurePassword() {
    obscurePassword = !obscurePassword;
    _notify();
  }

  void toggleObscureConfirmation() {
    obscureConfirmation = !obscureConfirmation;
    _notify();
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(email)) return 'Masukkan email yang valid';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  String? validateConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != password) return 'Konfirmasi password tidak cocok';
    return null;
  }

  Future<RegisterResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isLoading) return const RegisterResult('Sedang memproses pendaftaran.');

    isLoading = true;
    _notify();
    try {
      final session = await _repository.register(
        name: name.trim(),
        email: email.trim(),
        password: password,
      );
      if (session == null) {
        return const RegisterResult('Akun gagal disimpan. Silakan coba lagi.');
      }
      return RegisterResult(
        'Pendaftaran berhasil.',
        success: true,
        session: session,
      );
    } on PlatformException {
      return const RegisterResult('Penyimpanan akun tidak dapat diakses.');
    } on ApiException catch (error) {
      return RegisterResult(error.message);
    } on StateError catch (error) {
      return RegisterResult(error.message.toString());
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
