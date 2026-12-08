import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/theme.dart';
import '../controllers/ai_scanner_controller.dart';

/// Status persetujuan pemindaian wajah.
enum FaceConsentStatus {
  unknown,
  granted,
  declined,
}

/// Menyimpan dan mengelola persetujuan eksplisit pengguna sebelum foto wajah dikirim.
///
/// Persetujuan ini wajib untuk kepatuhan UU PDP No. 27/2022 yang classifies
/// data biometrik sebagai data pribadi yang bersifat spesifik.
class FaceConsentService {
  static const String _preferenceKey = 'face_scan_consent_v1';
  static const String _consentTimestampKey = 'face_scan_consent_at_v1';

  static Future<FaceConsentStatus> readStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_preferenceKey);
      return switch (value) {
        'granted' => FaceConsentStatus.granted,
        'declined' => FaceConsentStatus.declined,
        _ => FaceConsentStatus.unknown,
      };
    } catch (_) {
      return FaceConsentStatus.unknown;
    }
  }

  static Future<void> grant() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferenceKey, 'granted');
    await prefs.setString(
      _consentTimestampKey,
      DateTime.now().toIso8601String(),
    );
  }

  static Future<void> decline() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferenceKey, 'declined');
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_preferenceKey);
    await prefs.remove(_consentTimestampKey);
  }

  /// Menampilkan dialog persetujuan. Mengembalikan true bila pengguna setuju.
  static Future<bool> requestConsent(BuildContext context) async {
    final hasAgreed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Icons.privacy_tip_outlined,
                color: BlackstoneTheme.primaryGold, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Izin Analisis Wajah',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: BlackstoneTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sebelum kami memproses foto wajah Anda, mohon baca dulu:',
                style: TextStyle(
                  fontSize: 12,
                  color: BlackstoneTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              const _ConsentPoint(
                icon: Icons.delete_forever_outlined,
                title: 'Foto tidak disimpan',
                body: 'Foto hanya diproses untuk menghitung bentuk wajah, '
                    'lalu langsung dihapus dari memori. Kami tidak '
                    'menyimpan foto ke server maupun database.',
              ),
              const _ConsentPoint(
                icon: Icons.insights_outlined,
                title: 'Hanya hasil yang dikirim',
                body: 'Yang dikirim ke database hanya bentuk wajah dan '
                    'pilihan gaya, bukan foto.',
              ),
              const _ConsentPoint(
                icon: Icons.verified_user_outlined,
                title: 'Bisa ditarik kapan saja',
                body: 'Anda dapat mencabut persetujuan ini kapan saja '
                    'lewat halaman Profil, lalu menghapus data riwayat.',
              ),
              const SizedBox(height: 12),
              const Text(
                'Dengan memilih "Saya Setuju", Anda mengonfirmasi bahwa foto '
                'yang dipilih adalah milik Anda sendiri.',
                style: TextStyle(
                  fontSize: 11,
                  color: BlackstoneTheme.textMuted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Nanti Saja',
              style: TextStyle(color: BlackstoneTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BlackstoneTheme.primaryGold,
              foregroundColor: Colors.black,
            ),
            child: const Text(
              'Saya Setuju',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    final agreed = hasAgreed ?? false;
    if (agreed) {
      await grant();
    } else {
      await decline();
    }
    return agreed;
  }

  /// Dipakai di halaman Profil untuk mencabut persetujuan dan menghapus data.
  static Future<void> showRevokeDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Cabut Izin Wajah',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
        content: const Text(
          'Pemindaian wajah akan dinonaktifkan dan pilihan gaya dari hasil '
          'analisis sebelumnya akan dihapus dari perangkat ini.',
          style: TextStyle(
            fontSize: 12,
            color: BlackstoneTheme.textSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: BlackstoneTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Cabut Izin',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await reset();
      Get.find<AiScannerController>().clearScanResult();
      Get.snackbar(
        'Izin dicabut',
        'Riwayat analisis wajah di perangkat ini telah dihapus.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    }
  }
}

class _ConsentPoint extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _ConsentPoint({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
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