import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/auth_controller.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController authCtrl = Get.find<AuthController>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  UserRole selectedRole = UserRole.customer;

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) {
      return 'Nomor handphone wajib diisi';
    }
    if (digits.replaceAll('+', '').length < 9) {
      return 'Nomor handphone terlalu pendek';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if ((value ?? '').length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  Future<void> _submitLogin() async {
    FocusScope.of(context).unfocus();
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) {
      Get.snackbar(
        'Data belum lengkap',
        'Periksa nomor handphone dan kata sandi Anda.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    await authCtrl.login(
      phoneNumber: phoneController.text,
      password: passController.text,
      role: selectedRole,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: formKey,
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Brand Logo & Tagline
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.primaryGold,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: BlackstoneTheme.primaryGold.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.content_cut, color: Colors.black, size: 36),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'BLACKSTONE',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                      color: BlackstoneTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'BARBERSHOP & ON-DEMAND GROOMING',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: BlackstoneTheme.primaryGold,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // 2. Role Selector Tabs
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BlackstoneTheme.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedRole = UserRole.customer;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedRole == UserRole.customer ? BlackstoneTheme.primaryGold : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Pelanggan',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: selectedRole == UserRole.customer ? Colors.black : BlackstoneTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedRole = UserRole.barber;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedRole == UserRole.barber ? BlackstoneTheme.primaryGold : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Mitra Barber',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: selectedRole == UserRole.barber ? Colors.black : BlackstoneTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // 3. Form Inputs
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Nomor Handphone',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BlackstoneTheme.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: _validatePhone,
                    style: const TextStyle(color: BlackstoneTheme.textPrimary, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: '0811 9876 543',
                      hintStyle: const TextStyle(color: BlackstoneTheme.textMuted),
                      prefixIcon: const Icon(Icons.phone_iphone, color: BlackstoneTheme.primaryGold, size: 20),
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
                        borderSide: const BorderSide(color: BlackstoneTheme.primaryGold, width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Kata Sandi',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BlackstoneTheme.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: passController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    validator: _validatePassword,
                    onFieldSubmitted: (_) => _submitLogin(),
                    style: const TextStyle(color: BlackstoneTheme.textPrimary, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline, color: BlackstoneTheme.primaryGold, size: 20),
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
                        borderSide: const BorderSide(color: BlackstoneTheme.primaryGold, width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // 4. Primary Login Button
                  Obx(() => SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: authCtrl.isLoading.value ? null : _submitLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BlackstoneTheme.primaryGold,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: authCtrl.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.black)
                          : Text(
                              selectedRole == UserRole.barber ? 'MASUK KE BARBER DASHBOARD' : 'MASUK KE CUSTOMER APP',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                            ),
                    ),
                  )),

                  const SizedBox(height: 18),

                  // Demo account hint
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: BlackstoneTheme.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline,
                                size: 14, color: BlackstoneTheme.primaryGold),
                            const SizedBox(width: 8),
                            const Text(
                              'Akun demo',
                              style: TextStyle(
                                color: BlackstoneTheme.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Pelanggan: +628123456789\nBarber: +628119876543\nKata sandi: Blackstone123',
                          style: const TextStyle(
                            color: BlackstoneTheme.textSecondary,
                            fontSize: 10,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            phoneController.text = selectedRole == UserRole.barber
                                ? '+628119876543'
                                : '+628123456789';
                            passController.text = 'Blackstone123';
                            Get.snackbar(
                              'Akun demo diisi',
                              'Nomor dan kata sandi demo sudah dikuncikan. Tekan tombol masuk.',
                              backgroundColor: BlackstoneTheme.surfaceElevated,
                              colorText: BlackstoneTheme.textPrimary,
                              duration: const Duration(seconds: 3),
                            );
                          },
                          child: const Text(
                            'Isi otomatis akun demo',
                            style: TextStyle(
                              color: BlackstoneTheme.primaryGold,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (selectedRole == UserRole.customer) ...[
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => Get.to(() => const RegisterScreen()),
                      child: const Text(
                        'Belum punya akun? Daftar sekarang',
                        style: TextStyle(
                          color: BlackstoneTheme.primaryGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    passController.dispose();
    super.dispose();
  }
}
