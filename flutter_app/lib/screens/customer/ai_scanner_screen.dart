import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/theme.dart';
import '../../controllers/ai_scanner_controller.dart';
import '../../models/ai_style_model.dart';
import '../../services/face_consent_service.dart';
import 'home_service_booking_screen.dart';

class AiScannerScreen extends StatefulWidget {
  const AiScannerScreen({super.key});

  @override
  State<AiScannerScreen> createState() => _AiScannerScreenState();
}

class _AiScannerScreenState extends State<AiScannerScreen> {
  late final AiScannerController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<AiScannerController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back, color: BlackstoneTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'AI SCANNER',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
        actions: [
          Obx(
            () => controller.consentGranted.value
                ? IconButton(
                    tooltip: 'Cabut izin wajah',
                    icon: const Icon(Icons.privacy_tip_outlined,
                        color: BlackstoneTheme.success),
                    onPressed: () async {
                      await FaceConsentService.showRevokeDialog(context);
                    },
                  )
                : const SizedBox.shrink(),
          ),
          IconButton(
            icon: const Icon(Icons.help_outline,
                color: BlackstoneTheme.textSecondary),
            onPressed: () => _showPrivacyInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Pratinjau foto + overlay bingkai
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Obx(() => _buildPreview(controller)),
                    // Dibungkus Obx agar garis pemindaian ikut rebuild
                    // saat status isScanning berubah.
                    Obx(
                      () => _ViewfinderOverlay(scanning: controller.isScanning.value),
                    ),
                    // Label bentuk wajah
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Obx(() => _buildShapeBadge(controller)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 2. Aksi pemindaian + status privasi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Obx(
                  () => SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: controller.isScanning.value
                          ? null
                          : controller.runScan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BlackstoneTheme.primaryGold,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor: BlackstoneTheme.surfaceElevated,
                        disabledForegroundColor: BlackstoneTheme.textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: controller.isScanning.value
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      color: Colors.black, strokeWidth: 2),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'MENGANALISIS WAJAH...',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  controller.hasScanned.value
                                      ? Icons.refresh
                                      : Icons.photo_camera_back_outlined,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  controller.hasScanned.value
                                      ? 'PINDAI ULANG DENGAN FOTO LAIN'
                                      : 'PILIH FOTO WAJAH',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        controller.consentGranted.value
                            ? Icons.lock_outline
                            : Icons.lock_open_outlined,
                        size: 12,
                        color: controller.consentGranted.value
                            ? BlackstoneTheme.success
                            : BlackstoneTheme.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        controller.consentGranted.value
                            ? 'Foto diproses lalu langsung dihapus'
                            : 'Izin belum diberikan',
                        style: TextStyle(
                          fontSize: 10,
                          color: controller.consentGranted.value
                              ? BlackstoneTheme.success
                              : BlackstoneTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 3. Rekomendasi gaya
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rekomendasi Gaya',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: BlackstoneTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.hasScanned.value
                                ? 'Berdasarkan analisis bentuk wajah Anda'
                                : 'Contoh rekomendasi bentuk wajah oval',
                            style: const TextStyle(
                              fontSize: 11,
                              color: BlackstoneTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Obx(
                        () => Text(
                          '${controller.selectedStyleIndex.value + 1}/${controller.stylesList.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: BlackstoneTheme.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: Obx(
                      () => ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.stylesList.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final style = controller.stylesList[index];
                          final isSelected =
                              controller.selectedStyleIndex.value == index;
                          return _StyleCard(
                            style: style,
                            isSelected: isSelected,
                            onTap: () => controller.selectStyle(index),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. CTA
          Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(
              () => SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.stylesList.isEmpty
                      ? null
                      : () {
                          controller.applyToBookingAndProceed();
                          Get.to(() => const HomeServiceBookingScreen());
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BlackstoneTheme.primaryGold,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: BlackstoneTheme.surfaceElevated,
                    disabledForegroundColor: BlackstoneTheme.textMuted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'PILIH GAYA INI & CARI BARBER',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(AiScannerController controller) {
    final bytes = controller.previewImageBytes.value;
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _placeholderPreview(),
      );
    }
    return _placeholderPreview();
  }

  Widget _placeholderPreview() {
    return Container(
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A2A36), Color(0xFF17171C)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.face_retouching_natural,
            size: 44,
            color: BlackstoneTheme.primaryGold.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada foto dipilih',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BlackstoneTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              'Pilih foto wajah Anda sendiri. Foto diproses untuk menghitung '
              'bentuk wajah lalu langsung dihapus.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: BlackstoneTheme.textMuted,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShapeBadge(AiScannerController controller) {
    if (controller.isScanning.value) {
      return _badge(
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: BlackstoneTheme.primaryGold,
              ),
            ),
            SizedBox(width: 8),
            Text(
              'MEMINDAI WAJAH...',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (!controller.hasScanned.value) {
      return _badge(
        child: const Text(
          'PILIH FOTO UNTUK MEMULAI',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: Colors.white,
          ),
        ),
      );
    }

    return _badge(
      borderColor: BlackstoneTheme.success,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, color: BlackstoneTheme.success, size: 10),
          const SizedBox(width: 8),
          Text(
            'BENTUK: ${controller.detectedShape.value.toUpperCase()} '
            '(${(controller.confidence.value * 100).round()}%)',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge({required Widget child, Color borderColor = BlackstoneTheme.borderSubtle}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }

  void _showPrivacyInfo(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Bagaimana data wajah Anda ditangani',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _privacyRow(
                Icons.delete_forever_outlined,
                'Tidak disimpan',
                'Foto hanya diproses di memori server, lalu dihapus. '
                    'Tidak ada foto yang masuk database atau penyimpanan.',
              ),
              _privacyRow(
                Icons.cloud_off_outlined,
                'Dikirim terenkripsi',
                'Foto dikirim lewat koneksi HTTPS/JWT yang terverifikasi ke '
                    'AI Vision Engine milik Blackstone sendiri.',
              ),
              _privacyRow(
                Icons.verified_user_outlined,
                'Butuh persetujuan',
                'Tanpa persetujuan eksplisit, aplikasi tidak dapat mengakses '
                    'galeri untuk pemindaian wajah.',
              ),
              _privacyRow(
                Icons.settings_outlined,
                'Bisa dicabut',
                'Cabut izin kapan saja lewat ikon gembok di kanan atas, atau '
                    'hapus seluruh data dari menu Profil.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Mengerti',
              style: TextStyle(color: BlackstoneTheme.primaryGold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _privacyRow(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: BlackstoneTheme.primaryGold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: BlackstoneTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 11,
                    color: BlackstoneTheme.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bingkai(Viewfinder) dengan sudut emas dan garis pemindaian.
class _ViewfinderOverlay extends StatelessWidget {
  final bool scanning;

  const _ViewfinderOverlay({required this.scanning});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        margin: const EdgeInsets.all(20),
        child: Stack(
          children: [
            for (final corner in const [
              (Alignment.topLeft, true, false),
              (Alignment.topRight, false, true),
              (Alignment.bottomLeft, true, false),
              (Alignment.bottomRight, false, true),
            ])
              Align(
                alignment: corner.$1,
                child: _CornerBracket(
                  top: corner.$1 == Alignment.topLeft ||
                      corner.$1 == Alignment.topRight,
                  left: corner.$2,
                ),
              ),
            if (scanning)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.primaryGold,
                    boxShadow: [
                      BoxShadow(
                        color: BlackstoneTheme.primaryGold
                            .withValues(alpha: 0.8),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final bool top;
  final bool left;

  const _CornerBracket({required this.top, required this.left});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? const BorderSide(color: BlackstoneTheme.primaryGold, width: 3)
              : BorderSide.none,
          bottom: top
              ? BorderSide.none
              : const BorderSide(color: BlackstoneTheme.primaryGold, width: 3),
          left: left
              ? const BorderSide(color: BlackstoneTheme.primaryGold, width: 3)
              : BorderSide.none,
          right: left
              ? BorderSide.none
              : const BorderSide(color: BlackstoneTheme.primaryGold, width: 3),
        ),
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  final AiStyleModel style;
  final bool isSelected;
  final VoidCallback onTap;

  const _StyleCard({
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 150,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? BlackstoneTheme.primaryGold
                : BlackstoneTheme.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    style.imageUrl,
                    width: 130,
                    height: 88,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      width: 130,
                      height: 88,
                      color: BlackstoneTheme.surfaceElevated,
                      child: const Icon(Icons.image_not_supported_outlined,
                          color: BlackstoneTheme.textMuted, size: 20),
                    ),
                  ),
                ),
                if (isSelected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: BlackstoneTheme.primaryGold,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, size: 12, color: Colors.black),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              style.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: BlackstoneTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              style.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                color: BlackstoneTheme.textMuted,
              ),
            ),
            const Spacer(),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'MATCH ${style.matchPercentage}%',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: BlackstoneTheme.primaryGold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}