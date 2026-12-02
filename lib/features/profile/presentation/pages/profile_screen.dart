import 'package:flutter/material.dart';

import '../../../../core/config/routes.dart';
import '../../data/profile_repository.dart';
import '../controller/profile_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    this.userName,
    this.onUserNameChanged,
    this.repository,
    super.key,
  });

  final String? userName;
  final ValueChanged<String>? onUserNameChanged;
  final ProfileRepository? repository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _cream = Color(0xFFFFF8EA);
  static const _brown = Color(0xFF4B291F);
  static const _terracotta = Color(0xFFA44132);

  late final ProfileController _controller;
  late final TextEditingController _nameController;
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = ProfileController(repository: widget.repository);
    _nameController = TextEditingController(
      text: widget.userName ?? '',
    );
    _loadSession();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final error = await _controller.loadSession(
      initialUserName: widget.userName,
    );
    if (!mounted) return;
    final name = _controller.userName;
    if (_controller.isLoggedIn == true && name != null) {
      _nameController.text = name;
    }
    _emailController.text = _controller.userEmail ?? '';
    if (error != null) _showMessage(error);
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final result = await _controller.saveProfile(
      name: name,
      currentPassword: _currentPasswordController.text,
      password: _passwordController.text,
      confirmation: _confirmationController.text,
    );
    if (!mounted) return;
    if (result.success) widget.onUserNameChanged?.call(name);
    _showMessage(result.message);
    if (result.success) {
      _currentPasswordController.clear();
      _passwordController.clear();
      _confirmationController.clear();
    }
  }

  Future<void> _logout() async {
    final result = await _controller.logout();
    if (!mounted) return;
    if (!result.success) {
      _showMessage(result.message);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  void _openLogin() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  void _openRegister() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.register,
      (_) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Profile'),
        toolbarHeight: 48,
        backgroundColor: _cream,
        foregroundColor: _brown,
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final isLoggedIn = _controller.isLoggedIn;
          if (isLoggedIn == null) {
            return const Center(
              child: CircularProgressIndicator(color: _terracotta),
            );
          }
          return isLoggedIn
              ? _buildAuthenticatedProfile()
              : _buildGuestProfile();
        },
      ),
    );
  }

  Widget _buildAuthenticatedProfile() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const _ProfileHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 26, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProfileField(
                  label: 'Nama Lengkap',
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  label: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  readOnly: true,
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  label: 'Password Saat Ini',
                  controller: _currentPasswordController,
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  label: 'Ubah Password',
                  controller: _passwordController,
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                _ProfileField(
                  label: 'Konfirmasi Password',
                  controller: _confirmationController,
                  obscureText: true,
                ),
                const SizedBox(height: 28),
                Center(
                  child: SizedBox(
                    width: 140,
                    child: FilledButton(
                      onPressed: _saveProfile,
                      style: FilledButton.styleFrom(
                        backgroundColor: _terracotta,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Simpan'),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: SizedBox(
                    width: 140,
                    child: FilledButton(
                      onPressed: _logout,
                      style: FilledButton.styleFrom(
                        backgroundColor: _terracotta,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Logout'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestProfile() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const _ProfileHeader(showEditButton: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
            child: Column(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  color: _terracotta,
                  size: 42,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kamu belum login',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _brown,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Masuk untuk melihat dan mengelola profilmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF75665A),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 180,
                  child: FilledButton(
                    onPressed: _openLogin,
                    style: FilledButton.styleFrom(
                      backgroundColor: _terracotta,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Login'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _openRegister,
                  style: TextButton.styleFrom(foregroundColor: _brown),
                  child: const Text('Belum punya akun? Daftar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({this.showEditButton = true});

  static const _brown = Color(0xFF4B291F);
  static const _cream = Color(0xFFFFF8EA);
  static const _gold = Color(0xFFC4933F);

  final bool showEditButton;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 184,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _CurvedHeaderClipper(),
              child: const ColoredBox(color: _brown),
            ),
          ),
          Positioned(
            top: 24,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: _cream,
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                radius: 49,
                backgroundColor: Color(0xFF8A6653),
                child: Icon(Icons.person, size: 54, color: _cream),
              ),
            ),
          ),
          if (showEditButton)
            Positioned(
              top: 105,
              left: MediaQuery.sizeOf(context).width / 2 + 28,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _cream,
                  shape: BoxShape.circle,
                  border: Border.all(color: _gold, width: 1.5),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(5),
                  child: Icon(Icons.edit, size: 13, color: _brown),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height * 0.38)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.94,
        size.width * 0.82,
        size.height * 0.94,
        size.width,
        size.height * 0.38,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool readOnly;

  static const _brown = Color(0xFF4B291F);
  static const _gold = Color(0xFFC4933F);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(
            label,
            style: const TextStyle(
              color: _brown,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            obscureText: obscureText,
            readOnly: readOnly,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: _brown,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: _gold, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: _gold, width: 2),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: _gold, width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}