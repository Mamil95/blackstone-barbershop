import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../config/theme.dart';
import '../models/ai_style_model.dart';
import '../services/ai_face_scan_service.dart';
import '../services/face_consent_service.dart';
import 'booking_controller.dart';

class AiScannerController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  final RxBool isScanning = false.obs;
  final RxBool hasScanned = false.obs;
  final RxBool consentGranted = false.obs;
  final RxString detectedShape = 'Oval'.obs;
  final RxDouble confidence = 0.94.obs;
  final RxInt selectedStyleIndex = 1.obs;
  final RxString errorMessage = ''.obs;

  /// URL gambar pratinjau lokal (dari galeri). Tidak pernah diunggah ke mana pun
  /// selain AI Vision Engine saat pemindaian berjalan.
  final RxnString previewImagePath = RxnString();
  final Rxn<Uint8List> previewImageBytes = Rxn<Uint8List>();

  final RxList<AiStyleModel> stylesList = <AiStyleModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    stylesList.assignAll(AiStyleModel.sampleRecommendations);
    unawaitedConsentCheck();
  }

  void unawaitedConsentCheck() {
    FaceConsentService.readStatus().then((status) {
      consentGranted.value = status == FaceConsentStatus.granted;
    });
  }

  /// Alur utama: cek izin → pilih foto → kirim ke AI Vision Engine.
  Future<void> runScan() async {
    if (isScanning.value) return;

    if (!consentGranted.value) {
      final agreed = await FaceConsentService.requestConsent(
        Get.context ?? Get.overlayContext!,
      );
      if (!agreed) {
        _showMessage(
          'Izin Belum Diberikan',
          'Analisis wajah tidak dapat dijalankan tanpa persetujuan Anda.',
        );
        return;
      }
      consentGranted.value = true;
    }

    errorMessage.value = '';
    isScanning.value = true;

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        // Batas 4 MB agar sesuai client's limit dan server limit.
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 88,
      );

      if (picked == null) {
        // Pengguna membatalkan — bukan error.
        isScanning.value = false;
        return;
      }

      final bytes = await picked.readAsBytes();
      previewImagePath.value = picked.path;
      previewImageBytes.value = bytes;

      final result = await AiFaceScanService.scanFace(
        imageBytes: bytes,
        fileName: picked.name,
      );

      if (!result.faceDetected) {
        throw const AiScanException(
            'Wajah tidak terdeteksi. Coba foto dengan pencahayaan lebih terang.');
      }

      detectedShape.value = _titleCase(result.faceShape);
      confidence.value = result.confidence;
      hasScanned.value = true;

      if (result.recommendations.isNotEmpty) {
        stylesList.assignAll(
          result.recommendations.map(
            (style) => AiStyleModel(
              id: style.id,
              name: style.name,
              subtitle: style.tagline,
              matchPercentage: style.matchPercentage,
              imageUrl: style.imageUrl,
              notes: style.barberNotes,
            ),
          ),
        );
        selectedStyleIndex.value = 0;
      }

      debugPrint(
          '[AI SCAN] shape=${result.faceShape} conf=${result.confidence} took=${result.processingTimeMs}ms');
    } on AiScanException catch (error) {
      errorMessage.value = error.message;
      _showMessage('Analisis Wajah Gagal', error.message);
    } catch (error) {
      debugPrint('[AI SCAN] unexpected error: $error');
      errorMessage.value = 'Terjadi kesalahan tak terduga saat memproses wajah.';
      _showMessage('Analisis Wajah Gagal', errorMessage.value);
    } finally {
      isScanning.value = false;
    }
  }

  /// Menghapus hasil pindaian dan data lokal terkait biometrik.
  void clearScanResult() {
    hasScanned.value = false;
    previewImagePath.value = null;
    previewImageBytes.value = null;
    errorMessage.value = '';
    detectedShape.value = 'Oval';
    confidence.value = 0.94;
    stylesList.assignAll(AiStyleModel.sampleRecommendations);
    selectedStyleIndex.value = 1;
    consentGranted.value = false;
  }

  void selectStyle(int index) {
    selectedStyleIndex.value = index;
  }

  AiStyleModel get currentSelectedStyle {
    if (stylesList.isEmpty) {
      return AiStyleModel.sampleRecommendations.first;
    }
    if (selectedStyleIndex.value < 0 ||
        selectedStyleIndex.value >= stylesList.length) {
      return stylesList.first;
    }
    return stylesList[selectedStyleIndex.value];
  }

  void applyToBookingAndProceed() {
    Get.find<BookingController>().selectedAiStyle.value = currentSelectedStyle;
  }

  void _showMessage(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: BlackstoneTheme.surfaceElevated,
      colorText: BlackstoneTheme.textPrimary,
      duration: const Duration(seconds: 5),
    );
  }

  static String _titleCase(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }
}