import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'config/theme.dart';
import 'controllers/ai_scanner_controller.dart';
import 'controllers/auth_controller.dart';
import 'screens/auth/login_screen.dart';
import 'screens/barber/barber_main_screen.dart';
import 'screens/customer/customer_main_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: BlackstoneTheme.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  Get.put(AuthController(), permanent: true);
  // Dijadikan permanen agar izin wajah yang sudah disetujui tidak hilang
  // saat berpindah tab, dan hasil pindaian tidak hilang saat navigasi.
  Get.put(AiScannerController(), permanent: true);
  runApp(const BlackstoneApp());
}

class BlackstoneApp extends StatelessWidget {
  const BlackstoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    return GetMaterialApp(
      title: 'Blackstone Barbershop',
      debugShowCheckedModeBanner: false,
      theme: BlackstoneTheme.darkTheme,
      home: Obx(() {
        if (authController.isLoading.value && !authController.isLoggedIn.value) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!authController.isLoggedIn.value) {
          return const LoginScreen();
        }
        return authController.currentRole.value == UserRole.barber
            ? const BarberMainScreen()
            : const CustomerMainScreen();
      }),
    );
  }
}
