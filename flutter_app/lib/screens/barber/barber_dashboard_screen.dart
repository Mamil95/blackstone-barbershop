import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../controllers/auth_controller.dart';
import '../../models/barber_order_model.dart';
import '../../services/api_service.dart';

class BarberDashboardScreen extends StatefulWidget {
  const BarberDashboardScreen({super.key});

  @override
  State<BarberDashboardScreen> createState() => _BarberDashboardScreenState();
}

class _BarberDashboardScreenState extends State<BarberDashboardScreen> {
  bool _isOnline = true;
  bool _isLoadingOrders = true;
  String? _ordersError;
  List<BarberOrder> _activeOrders = [];
  final Set<int> _confirmingOrderIds = {};
  Timer? _ordersRefreshTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_loadActiveOrders());
    _ordersRefreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(_loadActiveOrders(showLoading: false)),
    );
  }

  @override
  void dispose() {
    _ordersRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadActiveOrders({bool showLoading = true}) async {
    if (showLoading && mounted) setState(() => _isLoadingOrders = true);
    try {
      final orders = await ApiService.getMyActiveBarberOrders();
      if (!mounted) return;
      setState(() {
        _activeOrders = orders;
        _ordersError = null;
        _isLoadingOrders = false;
      });
    } catch (error) {
      debugPrint('[BARBER ORDERS] Failed to load active orders: $error');
      if (!mounted) return;
      setState(() {
        _ordersError = error.toString().replaceFirst('Exception: ', '');
        _isLoadingOrders = false;
      });
    }
  }

  Future<void> _confirmCashPayment(BarberOrder order) async {
    if (_confirmingOrderIds.contains(order.id)) return;
    setState(() => _confirmingOrderIds.add(order.id));
    try {
      await ApiService.confirmCashPayment(order.id);
      await _loadActiveOrders(showLoading: false);
      if (!mounted) return;
      Get.snackbar(
        'Pembayaran dikonfirmasi',
        'Pesanan ${order.orderCode} sudah ditandai lunas.',
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    } catch (error) {
      debugPrint('[BARBER ORDERS] Cash confirmation failed: $error');
      if (!mounted) return;
      Get.snackbar(
        'Konfirmasi gagal',
        error.toString().replaceFirst('Exception: ', ''),
        backgroundColor: BlackstoneTheme.surfaceElevated,
        colorText: BlackstoneTheme.textPrimary,
      );
    } finally {
      if (mounted) setState(() => _confirmingOrderIds.remove(order.id));
    }
  }

  Widget _buildActiveOrders() {
    if (_isLoadingOrders) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: BlackstoneTheme.primaryGold),
        ),
      );
    }
    if (_ordersError != null && _activeOrders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BlackstoneTheme.borderSubtle),
        ),
        child: Column(
          children: [
            Text(
              _ordersError!,
              style: const TextStyle(color: BlackstoneTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () => _loadActiveOrders(),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    if (_activeOrders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BlackstoneTheme.borderSubtle),
        ),
        child: const Text(
          'Belum ada pesanan aktif.',
          textAlign: TextAlign.center,
          style: TextStyle(color: BlackstoneTheme.textSecondary),
        ),
      );
    }
    return Column(
      children: _activeOrders.map(_buildOrderCard).toList(),
    );
  }

  String get _barberName {
    final name = Get.find<AuthController>().userName.value.trim();
    return name.isEmpty ? 'Barber' : name;
  }

  Widget _buildOrderCard(BarberOrder order) {
    final needsConfirmation = order.needsCashConfirmation;
    final time = order.bookingTime.length >= 5
        ? order.bookingTime.substring(0, 5)
        : order.bookingTime;
    final date = order.bookingDate.length >= 10
        ? order.bookingDate.substring(0, 10)
        : order.bookingDate;
    final address = order.address.isEmpty
        ? (order.serviceType == 'IN_STORE'
            ? 'Pangkas di barbershop'
            : 'Alamat pelanggan belum tersedia')
        : order.address;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: needsConfirmation
              ? BlackstoneTheme.primaryGold.withValues(alpha: 0.6)
              : BlackstoneTheme.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: BlackstoneTheme.borderSubtle,
                child: Icon(Icons.person, color: BlackstoneTheme.textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      order.services.join(', '),
                      style: const TextStyle(
                        color: BlackstoneTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                order.serviceType == 'IN_STORE' ? 'DI TOKO' : 'HOME SERVICE',
                style: const TextStyle(
                  color: BlackstoneTheme.primaryGold,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$date • $time  |  $address',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: BlackstoneTheme.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                ).format(order.totalAmount),
                style: const TextStyle(
                  color: BlackstoneTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                needsConfirmation
                    ? 'COD • BELUM DIBAYAR'
                    : order.paymentStatus == 'PAID'
                        ? 'LUNAS'
                        : order.paymentStatus,
                style: TextStyle(
                  color: needsConfirmation
                      ? BlackstoneTheme.primaryGold
                      : order.paymentStatus == 'PAID'
                          ? BlackstoneTheme.success
                          : BlackstoneTheme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (needsConfirmation) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmingOrderIds.contains(order.id)
                    ? null
                    : () => _confirmCashPayment(order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BlackstoneTheme.primaryGold,
                  foregroundColor: Colors.black,
                ),
                child: _confirmingOrderIds.contains(order.id)
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Text('KONFIRMASI UANG DITERIMA'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header (Avatar, Greeting & Notification)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=120&q=80',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => Text(
                              'Halo, ${_barberName.split(' ').first}!',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: BlackstoneTheme.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Mitra Barber • Online',
                            style: TextStyle(
                              fontSize: 12,
                              color: BlackstoneTheme.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none,
                        color: BlackstoneTheme.textPrimary),
                    onPressed: () {},
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 2. Status Kehadiran Switch Card
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: BlackstoneTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: BlackstoneTheme.borderSubtle),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.signal_cellular_alt,
                            color: BlackstoneTheme.primaryGold, size: 20),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Status Kehadiran',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: BlackstoneTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Siap menerima pesanan',
                              style: TextStyle(
                                fontSize: 11,
                                color: BlackstoneTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch(
                      value: _isOnline,
                      activeThumbColor: BlackstoneTheme.success,
                      activeTrackColor:
                          BlackstoneTheme.success.withValues(alpha: 0.3),
                      onChanged: (val) => setState(() => _isOnline = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 3. Hero Earnings Gold Card: "PENDAPATAN HARI INI: Rp 845.000"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE5A93C), Color(0xFFF3C76F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'PENDAPATAN HARI INI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.black87,
                          ),
                        ),
                        Icon(Icons.trending_up, color: Colors.black87),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Rp 845.000',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: const [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Job',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '6 Selesai',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black),
                            ),
                          ],
                        ),
                        SizedBox(width: 40),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rating',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '4.9 / 5.0',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 4. PESANAN AKTIF - SEKARANG
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'PESANAN AKTIF',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textSecondary,
                    ),
                  ),
                  Text(
                    'SEKARANG',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: BlackstoneTheme.primaryGold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _buildActiveOrders(),

              const SizedBox(height: 24),

              // 5. JADWAL MENDATANG
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'JADWAL MENDATANG',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text(
                      'LIHAT KALENDER',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: BlackstoneTheme.primaryGold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _buildUpcomingCard(
                time: '14:30',
                type: 'In-Store',
                customerName: 'Budi Santoso',
                service: 'Classic Cut (30 min)',
              ),

              const SizedBox(height: 10),

              _buildUpcomingCard(
                time: '16:00',
                type: 'Home',
                customerName: 'Kevin Wijaya',
                service: 'Hair Coloring (60 min)',
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingCard({
    required String time,
    required String type,
    required String customerName,
    required String service,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: BlackstoneTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  time,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textPrimary),
                ),
                Text(
                  type,
                  style: const TextStyle(
                      fontSize: 9,
                      color: BlackstoneTheme.primaryGold,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customerName,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: BlackstoneTheme.textPrimary),
                ),
                Text(
                  service,
                  style: const TextStyle(
                      fontSize: 11, color: BlackstoneTheme.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right,
              color: BlackstoneTheme.textMuted, size: 20),
        ],
      ),
    );
  }
}
