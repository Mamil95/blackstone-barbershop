import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../controllers/auth_controller.dart';
import '../models/ai_style_model.dart';
import '../models/barber_order_model.dart';
import 'storage_service.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await SecureStorageService.getToken();
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401) {
      debugPrint('[API 401] Unauthorized / Token expired.');
      if (Get.isRegistered<AuthController>()) {
        Get.find<AuthController>().logout();
      }
    } else {
      debugPrint('[API ${response.statusCode}] ${response.body}');
    }
    return null;
  }

  static String _responseError(http.Response response, String fallback) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        final message = body['message']?.toString();
        if (message != null && message.isNotEmpty) return message;
      }
    } on FormatException {
      return fallback;
    }
    return fallback;
  }

  static String? _lastErrorMessage;

  static String? takeLastErrorMessage() {
    final message = _lastErrorMessage;
    _lastErrorMessage = null;
    return message;
  }

  static Future<Map<String, dynamic>?> login({
    required String phoneNumber,
    required String password,
    required String role,
  }) async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/auth/login');
    _lastErrorMessage = null;
    try {
      final response = await http
          .post(
            url,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json'
            },
            body: jsonEncode({
              'phoneNumber': phoneNumber.trim(),
              'password': password,
              'role': role,
            }),
          )
          .timeout(const Duration(seconds: 15));
      final result = _handleResponse(response);
      if (result is Map<String, dynamic> && result['success'] == true) {
        final data = result['data'];
        return data is Map<String, dynamic> ? data : null;
      }
      _lastErrorMessage = _responseError(
        response,
        'Nomor handphone, kata sandi, atau peran tidak valid.',
      );
    } on TimeoutException {
      _lastErrorMessage = 'Server tidak merespons. Periksa koneksi Anda lalu coba lagi.';
      debugPrint('[API TIMEOUT] login: $url');
    } catch (e) {
      final detail = e.toString().toLowerCase();
      if (detail.contains('failed to fetch') ||
          detail.contains('connection refused') ||
          detail.contains('socketexception') ||
          detail.contains('network')) {
        final backendUri = Uri.parse(AppConstants.coreApiBaseUrl);
        final backendAddress = backendUri.hasAuthority
            ? backendUri.origin
            : AppConstants.coreApiBaseUrl;
        _lastErrorMessage = 'Tidak dapat terhubung ke server. '
            'Pastikan backend berjalan di $backendAddress.';
      } else {
        _lastErrorMessage = 'Terjadi kesalahan jaringan saat masuk.';
      }
      debugPrint('[API ERROR] login: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phoneNumber,
    required String password,
    String? email,
  }) async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/auth/register');
    final response = await http
        .post(
          url,
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'fullName': fullName.trim(),
            'phoneNumber': phoneNumber.trim(),
            'password': password,
            if (email != null && email.trim().isNotEmpty)
              'email': email.trim(),
          }),
        )
        .timeout(const Duration(seconds: 15));
    final result = _handleResponse(response);
    if (result is Map<String, dynamic> &&
        result['success'] == true &&
        result['data'] is Map<String, dynamic>) {
      return result['data'] as Map<String, dynamic>;
    }
    throw Exception(_responseError(response, 'Pendaftaran gagal.'));
  }

  static Future<Map<String, dynamic>> getBarberProfile() async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/barbers/me/profile');
    final response = await http
        .get(url, headers: await _getHeaders())
        .timeout(const Duration(seconds: 15));
    final result = _handleResponse(response);
    if (result is Map<String, dynamic> &&
        result['success'] == true &&
        result['data'] is Map<String, dynamic>) {
      return result['data'] as Map<String, dynamic>;
    }
    throw Exception(_responseError(response, 'Profil barber gagal dimuat.'));
  }

  static Future<Map<String, dynamic>> updateBarberProfile({
    required String fullName,
    required String phoneNumber,
    required String title,
    required int experienceYears,
    required bool homeServiceReady,
    String? email,
  }) async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/barbers/me/profile');
    final response = await http
        .patch(
          url,
          headers: await _getHeaders(),
          body: jsonEncode({
            'fullName': fullName.trim(),
            'phoneNumber': phoneNumber.trim(),
            'email': email?.trim(),
            'title': title.trim(),
            'experienceYears': experienceYears,
            'homeServiceReady': homeServiceReady,
          }),
        )
        .timeout(const Duration(seconds: 15));
    final result = _handleResponse(response);
    if (result is Map<String, dynamic> &&
        result['success'] == true &&
        result['data'] is Map<String, dynamic>) {
      return result['data'] as Map<String, dynamic>;
    }
    throw Exception(_responseError(response, 'Profil barber gagal diperbarui.'));
  }

  static Future<Map<String, dynamic>?> createOrder({
    required int barberId,
    required String serviceType,
    required String bookingDate,
    required String bookingTime,
    required String deliveryAddressTitle,
    required String deliveryAddressDetails,
    required List<int> serviceIds,
    String? aiShape,
    String? aiStyle,
    int? aiMatch,
    String? paymentMethod,
  }) async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/orders/create');
    final payload = {
      'barberId': barberId,
      'serviceType': serviceType,
      'bookingDate': bookingDate,
      'bookingTime': bookingTime,
      'deliveryAddressTitle': deliveryAddressTitle,
      'deliveryAddressDetails': deliveryAddressDetails,
      'serviceIds': serviceIds,
      'aiDetectedFaceShape': aiShape,
      'aiSelectedStyleName': aiStyle,
      'aiMatchPercentage': aiMatch,
      'paymentMethod': paymentMethod ?? 'QRIS',
    };
    try {
      final response = await http
          .post(
            url,
            headers: await _getHeaders(),
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));
      final result = _handleResponse(response);
      if (result is Map<String, dynamic> && result['success'] == true) {
        final data = result['data'];
        return data is Map<String, dynamic> ? data : null;
      }
      throw Exception(_responseError(response, 'Pesanan gagal dibuat.'));
    } catch (e) {
      debugPrint('[API ERROR] createOrder: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> getOrder(int orderId) async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/orders/$orderId');
    try {
      final response = await http
          .get(url, headers: await _getHeaders())
          .timeout(const Duration(seconds: 15));
      final result = _handleResponse(response);
      if (result is Map<String, dynamic> && result['success'] == true) {
        final data = result['data'];
        return data is Map<String, dynamic> ? data : null;
      }
    } catch (e) {
      debugPrint('[API ERROR] getOrder: $e');
    }
    return null;
  }

  static Future<List<BarberOrder>> getMyActiveBarberOrders() async {
    final url = Uri.parse('${AppConstants.coreApiBaseUrl}/orders/barber/me/active');
    final response = await http
        .get(url, headers: await _getHeaders())
        .timeout(const Duration(seconds: 15));
    final result = _handleResponse(response);
    if (result is Map<String, dynamic> && result['success'] == true) {
      final data = result['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(BarberOrder.fromJson)
            .toList();
      }
    }
    throw Exception(_responseError(response, 'Daftar pesanan barber gagal dimuat.'));
  }

  static Future<void> confirmCashPayment(int orderId) async {
    final url = Uri.parse(
        '${AppConstants.coreApiBaseUrl}/orders/$orderId/confirm-cash-payment');
    final response = await http
        .post(url, headers: await _getHeaders())
        .timeout(const Duration(seconds: 15));
    final result = _handleResponse(response);
    if (result is Map<String, dynamic> && result['success'] == true) return;
    throw Exception(_responseError(response, 'Konfirmasi pembayaran tunai gagal.'));
  }

  static Future<Map<String, dynamic>?> getBarberSchedule(
      int barberId, String date) async {
    final url =
        Uri.parse('${AppConstants.coreApiBaseUrl}/barbers/$barberId/schedule')
            .replace(queryParameters: {'date': date});
    try {
      final response = await http
          .get(url, headers: await _getHeaders())
          .timeout(const Duration(seconds: 15));
      final result = _handleResponse(response);
      return result is Map<String, dynamic> ? result : null;
    } catch (e) {
      debugPrint('[API ERROR] getBarberSchedule: $e');
      return null;
    }
  }

  static Future<List<AiStyleModel>> scanFaceImage(
      List<int> imageBytes, String filename) async {
    if (AppConstants.aiApiBaseUrl.isEmpty) {
      return AiStyleModel.sampleRecommendations;
    }
    final url = Uri.parse('${AppConstants.aiApiBaseUrl}/scan-face');
    try {
      var request = http.MultipartRequest('POST', url);
      request.files.add(
          http.MultipartFile.fromBytes('file', imageBytes, filename: filename));
      var streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['recommendations'] != null) {
          final List recs = data['recommendations'];
          return recs.map((e) => AiStyleModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      debugPrint('[API ERROR] AI scan: $e');
    }
    return AiStyleModel.sampleRecommendations;
  }

  static Future<Map<String, dynamic>?> getLiveTracking(int orderId) async {
    final url =
        Uri.parse('${AppConstants.coreApiBaseUrl}/tracking/order/$orderId');
    try {
      final response = await http
          .get(url, headers: await _getHeaders())
          .timeout(const Duration(seconds: 10));
      final result = _handleResponse(response);
      if (result is Map<String, dynamic> && result['success'] == true) {
        final data = result['data'];
        return data is Map<String, dynamic> ? data : null;
      }
      return null;
    } catch (e) {
      debugPrint('[API ERROR] tracking: $e');
      return null;
    }
  }
}
