import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/constants.dart';
import 'storage_service.dart';

/// Hasil pembacaan validasi dari server AI.
class AiScanException implements Exception {
  final String message;
  final int? statusCode;

  const AiScanException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Satu rekomendasi gaya rambut hasil analisis AI.
class AiStyleRecommendation {
  final String id;
  final String name;
  final String tagline;
  final int matchPercentage;
  final String imageUrl;
  final String description;
  final String stylingTips;
  final String recommendedFade;
  final String barberNotes;

  const AiStyleRecommendation({
    required this.id,
    required this.name,
    required this.tagline,
    required this.matchPercentage,
    required this.imageUrl,
    required this.description,
    required this.stylingTips,
    required this.recommendedFade,
    required this.barberNotes,
  });

  factory AiStyleRecommendation.fromJson(Map<String, dynamic> json) {
    return AiStyleRecommendation(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      tagline: json['tagline']?.toString() ?? '',
      matchPercentage: (json['match_percentage'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      stylingTips: json['styling_tips']?.toString() ?? '',
      recommendedFade: json['recommended_fade']?.toString() ?? '',
      barberNotes: json['barber_notes']?.toString() ?? '',
    );
  }
}

/// Hasil lengkap scan wajah.
class AiScanResult {
  final bool faceDetected;
  final String faceShape;
  final double confidence;
  final List<AiStyleRecommendation> recommendations;
  final int processingTimeMs;

  const AiScanResult({
    required this.faceDetected,
    required this.faceShape,
    required this.confidence,
    required this.recommendations,
    required this.processingTimeMs,
  });

  factory AiScanResult.fromJson(Map<String, dynamic> json) {
    final rawList = json['recommendations'];
    final styles = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(AiStyleRecommendation.fromJson)
            .toList()
        : <AiStyleRecommendation>[];
    return AiScanResult(
      faceDetected: json['face_detected'] == true,
      faceShape: json['face_shape']?.toString() ?? 'UNKNOWN',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      recommendations: styles,
      processingTimeMs: (json['processing_time_ms'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Mengirim foto wajah ke AI Vision Engine.
///
/// Catatan privasi: byte gambar hanya ditahan di memori selama request aktif
/// lalu dibuang. Tidak ada penulisan ke disk maupun database.
class AiFaceScanService {
  static const int _maxImageBytes = 4 * 1024 * 1024; // di bawah batas server 5 MB

  /// Peta error jaringan ke pesan berbahasa Indonesia.
  static String _describeNetworkError(Object error) {
    final detail = error.toString().toLowerCase();
    if (detail.contains('failed to fetch') || detail.contains('connection refused')) {
      return 'Tidak dapat terhubung ke AI Vision Engine. '
          'Pastikan backend AI berjalan.';
    }
    if (detail.contains('timeout')) {
      return 'Server AI tidak merespons. Silakan coba lagi.';
    }
    return 'Terjadi kesalahan jaringan saat memproses wajah.';
  }

  /// Ambil pesan error dari body FastAPI (format `{"detail": "..."}`).
  static String? _extractDetail(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          if (first is Map && first['msg'] != null) {
            return first['msg'].toString();
          }
        }
      }
    } catch (_) {
      // Body bukan JSON — biarkan pesan generik yang dipakai.
    }
    return null;
  }

  /// Kirim [imageBytes] untuk dianalisis.
  ///
  /// Melempar [AiScanException] bila token tidak ada, gambar terlalu besar,
  /// server menolak, atau jaringan gagal.
  static Future<AiScanResult> scanFace({
    required Uint8List imageBytes,
    String fileName = 'face.jpg',
  }) async {
    if (imageBytes.isEmpty) {
      throw const AiScanException('Foto kosong. Silakan pilih ulang foto.');
    }
    if (imageBytes.length > _maxImageBytes) {
      throw const AiScanException(
          'Ukuran foto melebihi 4 MB. Pilih foto beresolusi lebih kecil.');
    }

    final token = await SecureStorageService.getToken();
    if (token == null || token.isEmpty) {
      throw const AiScanException(
          'Sesi Anda sudah berakhir. Silakan masuk kembali untuk memakai pemindaian wajah.');
    }

    final baseUrl = AppConstants.aiApiBaseUrl.isEmpty
        ? AppConstants.coreApiBaseUrl.replaceFirst(RegExp(r'/api/?$'), '')
        : AppConstants.aiApiBaseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    final uri = Uri.parse('$baseUrl/api/ai/scan-face');

    http.MultipartRequest request;
    try {
      request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..headers['Accept'] = 'application/json'
        ..files.add(
          http.MultipartFile.fromBytes('file', imageBytes, filename: fileName),
        );
    } catch (error) {
      throw AiScanException(_describeNetworkError(error));
    }

    try {
      final streamed =
          await request.send().timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        try {
          final decoded = jsonDecode(utf8.decode(response.bodyBytes));
          if (decoded is Map<String, dynamic>) {
            return AiScanResult.fromJson(decoded);
          }
        } on FormatException {
          throw const AiScanException(
              'Respons server tidak dapat dibaca. Silakan coba lagi.');
        }
        throw const AiScanException('Server mengembalikan data yang tidak valid.');
      }

      if (response.statusCode == 401) {
        throw const AiScanException(
            'Token tidak valid atau kedaluwarsa. Silakan masuk kembali.');
      }
      if (response.statusCode == 413) {
        throw const AiScanException('Ukuran foto melebihi batas 5 MB.');
      }
      if (response.statusCode == 415) {
        throw const AiScanException(
            'Format foto tidak didukung. Gunakan JPG, PNG, atau WebP.');
      }
      if (response.statusCode == 503) {
        throw const AiScanException(
            'AI Vision Engine belum dikonfigurasi. Hubungi admin.');
      }
      throw AiScanException(
        _extractDetail(response) ??
            'Analisis wajah gagal (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on AiScanException {
      rethrow;
    } catch (error) {
      throw AiScanException(_describeNetworkError(error));
    }
  }
}