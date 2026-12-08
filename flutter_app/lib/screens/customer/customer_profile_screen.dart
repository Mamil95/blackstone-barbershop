import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/ai_scanner_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/booking_controller.dart';
import '../../models/booking_order_model.dart';
import '../../services/face_consent_service.dart';
import 'order_tracking_screen.dart';

import '../barber/barber_home_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  Future<void> _logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceElevated,
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(color: BlackstoneTheme.textPrimary),
        ),
        content: const Text(
          'Anda akan kembali ke halaman masuk.',
          style: TextStyle(color: BlackstoneTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('BATAL'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'KELUAR',
              style: TextStyle(color: BlackstoneTheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await Get.find<AuthController>().logout();
    } catch (error) {
      debugPrint('[CUSTOMER PROFILE] Logout failed: $error');
      Get.snackbar(
        'Gagal keluar',
        'Sesi tidak dapat dihapus. Silakan coba lagi.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    }
  }

  /// Ketuk menu izin wajah: aktifkan bila belum, cabut bila sudah aktif.
  Future<void> _handleFaceConsentTap(AiScannerController scanner) async {
    if (scanner.consentGranted.value) {
      await FaceConsentService.showRevokeDialog(Get.context!);
      scanner.consentGranted.value = false;
      return;
    }
    final agreed = await FaceConsentService.requestConsent(Get.context!);
    scanner.consentGranted.value = agreed;
    Get.snackbar(
      agreed ? 'Izin Aktif' : 'Izin Belum Diberikan',
      agreed
          ? 'Anda dapat memakai pemindaian wajah pada tab AI Scan.'
          : 'Pemindaian wajah tidak diaktifkan.',
      backgroundColor: BlackstoneTheme.surfaceElevated,
      colorText: BlackstoneTheme.textPrimary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingCtrl = Get.find<BookingController>();
    final scanner = Get.find<AiScannerController>();

    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.surface,
        elevation: 0,
        title: const Text(
          'PROFIL AKUN',
          style: TextStyle(
            color: BlackstoneTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded,
                color: BlackstoneTheme.primaryGold),
            tooltip: 'Switch to Barber App',
            onPressed: () {
              Get.to(() => const BarberHomeScreen());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. User Info Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: BlackstoneTheme.primaryGold, width: 2),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=200',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Siska Amelia',
                          style: TextStyle(
                            color: BlackstoneTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'siska.amelia@gmail.com • +62 812-3456-7890',
                          style: TextStyle(
                            color: BlackstoneTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Gold Member ★ 240 Poin',
                          style: TextStyle(
                            color: BlackstoneTheme.primaryGold,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 2. Active Orders / History Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'STATUS PESANAN AKTIF',
                  style: TextStyle(
                    color: BlackstoneTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                Text(
                  'Riwayat Penuh',
                  style: TextStyle(
                    color: BlackstoneTheme.primaryGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 3. Active Order Card / Dynamic Orders
            Obx(() {
              final activeOrder = bookingCtrl.activeOrder.value;
              if (activeOrder == null) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BlackstoneTheme.borderSubtle),
                  ),
                  child: Column(
                    children: const [
                      Icon(Icons.history_outlined,
                          color: BlackstoneTheme.textMuted, size: 40),
                      SizedBox(height: 8),
                      Text(
                        'Belum ada pesanan aktif saat ini',
                        style: TextStyle(
                            color: BlackstoneTheme.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                );
              }

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: BlackstoneTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: BlackstoneTheme.primaryGold.withValues(alpha: 0.5),
                      width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          activeOrder.orderCode ?? '#ORDER-BK-8821',
                          style: const TextStyle(
                            color: BlackstoneTheme.primaryGold,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color:
                                BlackstoneTheme.success.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            activeOrder.status.name.toUpperCase(),
                            style: const TextStyle(
                              color: BlackstoneTheme.success,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Barber: ${activeOrder.barberName}',
                      style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Layanan: ${activeOrder.bookingType.label} (${activeOrder.scheduledDate ?? "Hari ini"}, ${activeOrder.scheduledTime ?? "10:30 WIB"})',
                      style: const TextStyle(
                        color: BlackstoneTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Total Bayar: Rp ${bookingCtrl.formatCurrency(activeOrder.totalAmount).replaceAll("Rp ", "")}',
                      style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.to(() => OrderTrackingScreen(order: activeOrder));
                        },
                        icon: const Icon(Icons.my_location, size: 16),
                        label: const Text(
                          'LACAK KEDATANGAN BARBER',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BlackstoneTheme.primaryGold,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // 4. Menu Settings List
            const Text(
              'PENGATURAN & AKUN',
              style: TextStyle(
                color: BlackstoneTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuItem(Icons.location_on_outlined, 'Alamat Tersimpan',
                'Jl. Jend Sudirman No. 12'),
            _buildMenuItem(Icons.payment_outlined, 'Metode Pembayaran',
                'QRIS, GoPay, Bank Transfer'),
            Obx(
              () => _buildMenuItem(
                scanner.consentGranted.value
                    ? Icons.privacy_tip_outlined
                    : Icons.face_retouching_natural,
                scanner.consentGranted.value
                    ? 'Izin Analisis Wajah'
                    : 'Hasil Scan AI Haircut',
                scanner.consentGranted.value
                    ? 'Aktif - ketuk untuk mencabut izin & menghapus data'
                    : 'Belum diaktifkan',
                onTap: () => _handleFaceConsentTap(scanner),
              ),
            ),
            _buildMenuItem(
                Icons.help_outline, 'Pusat Bantuan & CS', '24/7 Live Support'),
            _buildMenuItem(
              Icons.logout,
              'Keluar Akun',
              'Keluar dari akun pelanggan ini',
              isDanger: true,
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    String subtitle, {
    bool isDanger = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: BlackstoneTheme.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: BlackstoneTheme.borderSubtle),
          ),
          child: Row(
            children: [
              Icon(icon,
                  color:
                      isDanger ? Colors.redAccent : BlackstoneTheme.primaryGold,
                  size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isDanger
                            ? Colors.redAccent
                            : BlackstoneTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: BlackstoneTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: isDanger ? Colors.redAccent : BlackstoneTheme.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
