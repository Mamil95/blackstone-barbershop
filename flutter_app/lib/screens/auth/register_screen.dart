import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authController = Get.find<AuthController>();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final registered = await _authController.register(
      fullName: _nameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      password: _passwordController.text,
    );
    if (registered && mounted) {
      Get.back();
      Get.snackbar(
        'Pendaftaran berhasil',
        'Akun berhasil dibuat. Selamat datang di Blackstone Barbershop.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.content_cut,
                      color: BlackstoneTheme.primaryGold,
                      size: 36,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Buat akun pelanggan',
                      style: TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Daftar untuk memesan layanan Blackstone Barbershop.',
                      style: TextStyle(color: BlackstoneTheme.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    _field(
                      label: 'Nama lengkap',
                      controller: _nameController,
                      icon: Icons.person_outline,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Nama lengkap wajib diisi.'
                              : value.trim().length > 150
                                  ? 'Nama maksimal 150 karakter.'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Email (opsional)',
                      controller: _emailController,
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isNotEmpty &&
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                          return 'Format email tidak valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Nomor handphone',
                      controller: _phoneController,
                      icon: Icons.phone_iphone,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        final phone = value?.trim() ?? '';
                        return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(phone)
                            ? null
                            : 'Masukkan 8–15 digit, boleh diawali +.';
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Kata sandi (minimal 8 karakter)',
                      controller: _passwordController,
                      icon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: BlackstoneTheme.textSecondary,
                        ),
                      ),
                      validator: (value) {
                        final password = value ?? '';
                        if (password.length < 8) {
                          return 'Kata sandi minimal 8 karakter.';
                        }
                        if (password.length > 128 ||
                            utf8.encode(password).length > 72) {
                          return 'Kata sandi terlalu panjang.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Ulangi kata sandi',
                      controller: _confirmPasswordController,
                      icon: Icons.lock_reset_outlined,
                      obscureText: _obscureConfirmation,
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                            () => _obscureConfirmation = !_obscureConfirmation),
                        icon: Icon(
                          _obscureConfirmation
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: BlackstoneTheme.textSecondary,
                        ),
                      ),
                      validator: (value) => value != _passwordController.text
                          ? 'Konfirmasi kata sandi tidak cocok.'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              _authController.isLoading.value ? null : _submit,
                          child: _authController.isLoading.value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.black, strokeWidth: 2),
                                )
                              : const Text('DAFTAR & MASUK'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Pendaftaran mandiri tersedia untuk pelanggan. Akun mitra barber dibuat oleh admin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: BlackstoneTheme.textMuted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      style: const TextStyle(
        color: BlackstoneTheme.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: BlackstoneTheme.primaryGold, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: BlackstoneTheme.surfaceCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BlackstoneTheme.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BlackstoneTheme.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: BlackstoneTheme.primaryGold, width: 1.5),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
