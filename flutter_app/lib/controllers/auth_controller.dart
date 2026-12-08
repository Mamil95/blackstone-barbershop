import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum UserRole {
  customer,
  barber,
}

class AuthController extends GetxController {
  final RxBool isLoggedIn = false.obs;
  final Rx<UserRole> currentRole = UserRole.customer.obs;
  final RxString userName = ''.obs;
  final RxString userId = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkExistingSession();
  }

  Future<void> checkExistingSession() async {
    isLoading.value = true;
    try {
      final token = await SecureStorageService.getToken();
      final role = await SecureStorageService.getUserRole();
      final name = await SecureStorageService.getUserName();
      final id = await SecureStorageService.getUserId();
      final parts = token?.split('.');
      final isJwt = parts != null &&
          parts.length == 3 &&
          parts.every((part) => RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(part));

      if (isJwt && id != null && (role == 'BARBER' || role == 'CUSTOMER')) {
        isLoggedIn.value = true;
        userName.value = name ?? '';
        userId.value = id;
        currentRole.value = role == 'BARBER' ? UserRole.barber : UserRole.customer;
      } else if (token != null) {
        await SecureStorageService.clearAll();
      }
    } catch (e) {
      debugPrint('[AUTH] Session verification error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({
    required String phoneNumber,
    required String password,
    required UserRole role,
  }) async {
    isLoading.value = true;
    try {
      final requestedRole = role == UserRole.barber ? 'BARBER' : 'CUSTOMER';
      final response = await ApiService.login(
        phoneNumber: phoneNumber,
        password: password,
        role: requestedRole,
      );
      if (response == null ||
          response['token'] is! String ||
          response['userId'] == null) {
        final serverMessage = ApiService.takeLastErrorMessage();
        Get.snackbar(
          'Autentikasi gagal',
          serverMessage ??
              'Periksa nomor handphone, kata sandi, dan koneksi server.',
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
        return false;
      }

      final token = response['token'] as String;
      final tokenParts = token.split('.');
      if (tokenParts.length != 3 ||
          !tokenParts.every((part) => RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(part))) {
        throw const FormatException('Server returned an invalid access token.');
      }
      final name = response['fullName'] as String? ?? '';
      final id = response['userId'].toString();
      final roleFromServer =
          (response['role'] as String?)?.replaceAll('ROLE_', '').toUpperCase() ??
              requestedRole;
      await SecureStorageService.saveAuthData(
        token: token,
        role: roleFromServer,
        userId: id,
        userName: name,
      );

      isLoggedIn.value = true;
      currentRole.value =
          roleFromServer == 'BARBER' ? UserRole.barber : UserRole.customer;
      userName.value = name;
      userId.value = id;
      return true;
    } catch (e) {
      debugPrint('[AUTH ERROR] Login failed: $e');
      Get.snackbar(
        'Autentikasi gagal',
        ApiService.takeLastErrorMessage() ??
            'Terjadi kesalahan saat masuk. Silakan coba lagi.',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String phoneNumber,
    required String password,
    String? email,
  }) async {
    isLoading.value = true;
    try {
      final response = await ApiService.register(
        fullName: fullName,
        phoneNumber: phoneNumber,
        password: password,
        email: email,
      );
      if (response['token'] is! String ||
          response['userId'] == null ||
          response['role'] != 'CUSTOMER') {
        throw const FormatException('Data akun dari server tidak valid.');
      }

      final token = response['token'] as String;
      final tokenParts = token.split('.');
      if (tokenParts.length != 3 ||
          !tokenParts.every(
              (part) => RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(part))) {
        throw const FormatException('Server returned an invalid access token.');
      }
      final name = response['fullName'] as String? ?? fullName.trim();
      final id = response['userId'].toString();
      await SecureStorageService.saveAuthData(
        token: token,
        role: 'CUSTOMER',
        userId: id,
        userName: name,
      );

      isLoggedIn.value = true;
      currentRole.value = UserRole.customer;
      userName.value = name;
      userId.value = id;
      return true;
    } catch (error) {
      debugPrint('[AUTH ERROR] Registration failed: $error');
      Get.snackbar(
        'Pendaftaran gagal',
        error.toString().replaceFirst('Exception: ', ''),
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await SecureStorageService.clearAll();
    isLoggedIn.value = false;
    userName.value = '';
    userId.value = '';
    currentRole.value = UserRole.customer;
  }
}
