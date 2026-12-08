import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/auth_controller.dart';
import '../../models/barber_order_model.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';

class BarberProfileScreen extends StatefulWidget {
  const BarberProfileScreen({super.key});

  @override
  State<BarberProfileScreen> createState() => _BarberProfileScreenState();
}

class _BarberProfileScreenState extends State<BarberProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _titleController = TextEditingController();
  final _experienceController = TextEditingController();
  final _authController = Get.find<AuthController>();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  bool _isLoggingOut = false;
  bool _homeServiceReady = false;
  bool _isOnline = false;
  String? _errorMessage;
  String? _ordersError;
  List<BarberOrder> _activeOrders = [];
  double _rating = 0;
  int _totalReviews = 0;
  int _completedJobs = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadProfile());
    unawaited(_loadActiveOrders());
  }

  Future<void> _loadActiveOrders() async {
    try {
      final orders = await ApiService.getMyActiveBarberOrders();
      if (!mounted) return;
      setState(() {
        _activeOrders = orders;
        _ordersError = null;
      });
    } catch (error) {
      debugPrint('[BARBER PROFILE] Failed to load active jobs: $error');
      if (!mounted) return;
      setState(() {
        _ordersError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final profile = await ApiService.getBarberProfile();
      if (!mounted) return;
      _nameController.text = profile['fullName']?.toString() ?? '';
      _emailController.text = profile['email']?.toString() ?? '';
      _phoneController.text = profile['phoneNumber']?.toString() ?? '';
      _titleController.text = profile['title']?.toString() ?? '';
      _experienceController.text =
          (profile['experienceYears'] as num?)?.toInt().toString() ?? '0';
      setState(() {
        _homeServiceReady = profile['homeServiceReady'] == true;
        _isOnline = profile['isOnline'] == true;
        _rating = (profile['rating'] as num?)?.toDouble() ?? 0;
        _totalReviews = (profile['totalReviews'] as num?)?.toInt() ?? 0;
        _completedJobs = (profile['totalJobsCompleted'] as num?)?.toInt() ?? 0;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('[BARBER PROFILE] Failed to load profile: $error');
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final profile = await ApiService.updateBarberProfile(
        fullName: _nameController.text,
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        title: _titleController.text,
        experienceYears: int.parse(_experienceController.text),
        homeServiceReady: _homeServiceReady,
      );
      final name =
          profile['fullName']?.toString() ?? _nameController.text.trim();
      _nameController.text = name;
      _authController.userName.value = name;
      await SecureStorageService.saveUserName(name);
      if (!mounted) return;
      setState(() => _isEditing = false);
      Get.snackbar(
        'Profil tersimpan',
        'Informasi akun barber berhasil diperbarui.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    } catch (error) {
      debugPrint('[BARBER PROFILE] Failed to save profile: $error');
      if (!mounted) return;
      Get.snackbar(
        'Gagal menyimpan profil',
        error.toString().replaceFirst('Exception: ', ''),
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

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
    if (confirmed != true || _isLoggingOut) return;

    setState(() => _isLoggingOut = true);
    try {
      await _authController.logout();
    } catch (error) {
      debugPrint('[BARBER PROFILE] Logout failed: $error');
      if (!mounted) return;
      Get.snackbar(
        'Gagal keluar',
        'Sesi tidak dapat dihapus. Silakan coba lagi.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
      setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.background,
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
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: BlackstoneTheme.primaryGold,
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: BlackstoneTheme.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _loadProfile,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSummaryCard(),
                            const SizedBox(height: 20),
                            _buildSectionTitle('STATUS PESANAN AKTIF'),
                            const SizedBox(height: 10),
                            _buildActiveOrdersCard(),
                            const SizedBox(height: 22),
                            _buildSectionTitle('PENGATURAN & AKUN'),
                            const SizedBox(height: 10),
                            if (_isEditing) ...[
                              _buildEditForm(),
                            ] else ...[
                              _buildSettingTile(
                                icon: Icons.badge_outlined,
                                title: 'Informasi Profil',
                                subtitle:
                                    '${_titleController.text} • ${_experienceController.text} tahun pengalaman',
                                onTap: () => setState(() => _isEditing = true),
                              ),
                              const SizedBox(height: 8),
                              _buildSettingTile(
                                icon: Icons.phone_iphone,
                                title: 'Kontak Akun',
                                subtitle:
                                    '${_emailController.text.isEmpty ? 'Email belum diisi' : _emailController.text} • ${_phoneController.text}',
                                onTap: () => setState(() => _isEditing = true),
                              ),
                              const SizedBox(height: 8),
                              _buildSettingTile(
                                icon: Icons.home_work_outlined,
                                title: 'Home Service',
                                subtitle: _homeServiceReady
                                    ? 'Siap menerima pesanan ke lokasi pelanggan'
                                    : 'Belum menerima pesanan home service',
                                trailing: Switch(
                                  value: _homeServiceReady,
                                  activeThumbColor: BlackstoneTheme.primaryGold,
                                  onChanged: (value) =>
                                      _updateHomeServiceAvailability(value),
                                ),
                                onTap: () => _updateHomeServiceAvailability(
                                    !_homeServiceReady),
                              ),
                              const SizedBox(height: 8),
                              _buildSettingTile(
                                icon: Icons.help_outline,
                                title: 'Pusat Bantuan & CS',
                                subtitle: 'Hubungi admin jika butuh bantuan',
                                onTap: _showSupportInfo,
                              ),
                              const SizedBox(height: 8),
                              _buildSettingTile(
                                icon: Icons.logout,
                                title: 'Keluar Akun',
                                subtitle: 'Keluar dari akun mitra barber ini',
                                destructive: true,
                                trailing: _isLoggingOut
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: BlackstoneTheme.error,
                                        ),
                                      )
                                    : null,
                                onTap: _isLoggingOut ? null : _logout,
                              ),
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildEditForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        _field(
          label: 'Nama lengkap',
          controller: _nameController,
          icon: Icons.person_outline,
          capitalization: TextCapitalization.words,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Nama wajib diisi.';
            }
            return value.trim().length > 150 ? 'Maksimal 150 karakter.' : null;
          },
        ),
        const SizedBox(height: 14),
        _field(
          label: 'Email (opsional)',
          controller: _emailController,
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            final email = value?.trim() ?? '';
            if (email.isNotEmpty &&
                !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
              return 'Format email tidak valid.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _field(
          label: 'Nomor handphone',
          controller: _phoneController,
          icon: Icons.phone_iphone,
          keyboardType: TextInputType.phone,
          validator: (value) =>
              RegExp(r'^\+?[0-9]{8,15}$').hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Gunakan 8–15 digit, boleh diawali +.',
        ),
        const SizedBox(height: 14),
        _field(
          label: 'Gelar / spesialisasi',
          controller: _titleController,
          icon: Icons.content_cut,
          capitalization: TextCapitalization.words,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Gelar atau spesialisasi wajib diisi.';
            }
            return value.trim().length > 100 ? 'Maksimal 100 karakter.' : null;
          },
        ),
        const SizedBox(height: 14),
        _field(
          label: 'Pengalaman (tahun)',
          controller: _experienceController,
          icon: Icons.work_history_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            final years = int.tryParse(value ?? '');
            if (years == null || years < 0 || years > 60) {
              return 'Masukkan angka antara 0 dan 60.';
            }
            return null;
          },
        ),
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _homeServiceReady,
          activeThumbColor: BlackstoneTheme.primaryGold,
          title: const Text('Menerima home service'),
          subtitle: const Text(
              'Tampilkan kesiapan untuk melayani di lokasi pelanggan.'),
          onChanged: (value) => setState(() => _homeServiceReady = value),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    _isSaving ? null : () => setState(() => _isEditing = false),
                child: const Text('BATAL'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('SIMPAN'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActiveOrdersCard() {
    if (_ordersError != null && _activeOrders.isEmpty) {
      return _profileCard(
        child: Row(
          children: [
            Expanded(
              child: Text(
                _ordersError!,
                style: const TextStyle(color: BlackstoneTheme.textSecondary),
              ),
            ),
            IconButton(
              onPressed: _loadActiveOrders,
              icon:
                  const Icon(Icons.refresh, color: BlackstoneTheme.primaryGold),
            ),
          ],
        ),
      );
    }
    if (_activeOrders.isEmpty) {
      return _profileCard(
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.history, color: BlackstoneTheme.textMuted, size: 34),
                SizedBox(height: 8),
                Text(
                  'Belum ada pesanan aktif saat ini',
                  style: TextStyle(color: BlackstoneTheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final order = _activeOrders.first;
    final service = order.services.isEmpty
        ? 'Layanan barbershop'
        : order.services.join(', ');
    final address = order.address.isEmpty
        ? (order.serviceType == 'IN_STORE'
            ? 'Pangkas di barbershop'
            : 'Alamat pelanggan belum tersedia')
        : order.address;
    return _profileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline,
                  color: BlackstoneTheme.primaryGold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  order.customerName,
                  style: const TextStyle(
                    color: BlackstoneTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${_activeOrders.length} AKTIF',
                style: const TextStyle(
                  color: BlackstoneTheme.primaryGold,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$service • ${order.orderCode}',
            style: const TextStyle(color: BlackstoneTheme.textSecondary),
          ),
          const SizedBox(height: 5),
          Text(
            '$address • ${order.bookingDate} ${order.bookingTime}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: BlackstoneTheme.textMuted,
              fontSize: 12,
            ),
          ),
          if (order.needsCashConfirmation) ...[
            const SizedBox(height: 8),
            const Text(
              'COD • menunggu konfirmasi pembayaran',
              style: TextStyle(
                color: BlackstoneTheme.primaryGold,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: BlackstoneTheme.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    Widget? trailing,
    bool destructive = false,
  }) {
    final color =
        destructive ? BlackstoneTheme.error : BlackstoneTheme.primaryGold;
    return _profileCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: destructive
                          ? BlackstoneTheme.error
                          : BlackstoneTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: BlackstoneTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: destructive
                      ? BlackstoneTheme.error
                      : BlackstoneTheme.textMuted,
                ),
          ],
        ),
      ),
    );
  }

  Widget _profileCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: child,
    );
  }

  Future<void> _updateHomeServiceAvailability(bool value) async {
    final previousValue = _homeServiceReady;
    setState(() => _homeServiceReady = value);
    try {
      final profile = await ApiService.updateBarberProfile(
        fullName: _nameController.text,
        phoneNumber: _phoneController.text,
        title: _titleController.text,
        email: _emailController.text,
        experienceYears: int.tryParse(_experienceController.text) ?? 0,
        homeServiceReady: value,
      );
      if (!mounted) return;
      setState(() => _homeServiceReady = profile['homeServiceReady'] == true);
      Get.snackbar(
        'Preferensi tersimpan',
        value
            ? 'Anda siap menerima pesanan home service.'
            : 'Pesanan home service dinonaktifkan.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    } catch (error) {
      debugPrint('[BARBER PROFILE] Availability update failed: $error');
      if (!mounted) return;
      setState(() => _homeServiceReady = previousValue);
      Get.snackbar(
        'Gagal memperbarui preferensi',
        error.toString().replaceFirst('Exception: ', ''),
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    }
  }

  void _showSupportInfo() {
    Get.dialog<void>(
      AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceElevated,
        title: const Text(
          'Pusat Bantuan & CS',
          style: TextStyle(color: BlackstoneTheme.textPrimary),
        ),
        content: const Text(
          'Hubungi administrator Blackstone melalui kontak operasional yang diberikan saat pendaftaran mitra.',
          style: TextStyle(color: BlackstoneTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('TUTUP'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: BlackstoneTheme.primaryGold,
            child: Icon(Icons.content_cut, color: Colors.black, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    _authController.userName.value.isEmpty
                        ? 'Profil Mitra Barber'
                        : _authController.userName.value,
                    style: const TextStyle(
                      color: BlackstoneTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _emailController.text.isEmpty
                      ? _phoneController.text
                      : '${_emailController.text} • ${_phoneController.text}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: BlackstoneTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_titleController.text.isEmpty ? 'Mitra Barber' : _titleController.text} • ${_experienceController.text} tahun pengalaman',
                  style: const TextStyle(
                    color: BlackstoneTheme.primaryGold,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 22,
                  runSpacing: 8,
                  children: [
                    _stat(Icons.star, _rating.toStringAsFixed(1), 'Rating'),
                    _stat(Icons.reviews_outlined, '$_totalReviews', 'Ulasan'),
                    _stat(Icons.check_circle_outline, '$_completedJobs',
                        'Job selesai'),
                    _stat(
                      Icons.circle,
                      _isOnline ? 'Online' : 'Offline',
                      'Status',
                      color: _isOnline
                          ? BlackstoneTheme.success
                          : BlackstoneTheme.textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: _isEditing ? 'Tutup edit profil' : 'Edit profil',
            onPressed: () => setState(() => _isEditing = !_isEditing),
            icon: Icon(
              _isEditing ? Icons.close : Icons.edit_outlined,
              color: BlackstoneTheme.primaryGold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label, {Color? color}) {
    final statColor = color ?? BlackstoneTheme.primaryGold;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: statColor, size: 16),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            color: BlackstoneTheme.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: BlackstoneTheme.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      style: const TextStyle(color: BlackstoneTheme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: BlackstoneTheme.primaryGold, size: 20),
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
          borderSide: const BorderSide(
            color: BlackstoneTheme.primaryGold,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _titleController.dispose();
    _experienceController.dispose();
    super.dispose();
  }
}
