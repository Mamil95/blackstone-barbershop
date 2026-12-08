import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../models/booking_order_model.dart';
import 'barber_home_screen.dart';

/// Screen aktif bagi Barber yang sedang menjalankan tugas pangkas (In Progress / On The Way).
/// Menyediakan navigasi peta ke rumah pelanggan (Home Service) dan tombol aksi cepat step-by-step:
/// 1. "Menuju Lokasi" (On The Way)
/// 2. "Tiba di Lokasi & Mulai Pangkas" (In Progress)
/// 3. "Selesai Pangkas & Terima Pembayaran" (Completed)
class BarberActiveJobScreen extends StatefulWidget {
  final BookingOrder order;

  const BarberActiveJobScreen({
    super.key,
    required this.order,
  });

  @override
  State<BarberActiveJobScreen> createState() => _BarberActiveJobScreenState();
}

class _BarberActiveJobScreenState extends State<BarberActiveJobScreen> {
  late OrderStatus _currentJobStatus;

  @override
  void initState() {
    super.initState();
    _currentJobStatus = widget.order.status == OrderStatus.pending
        ? OrderStatus.confirmed
        : widget.order.status;
  }

  void _nextStep() {
    setState(() {
      if (_currentJobStatus == OrderStatus.confirmed) {
        _currentJobStatus = OrderStatus.onTheWay;
      } else if (_currentJobStatus == OrderStatus.onTheWay) {
        _currentJobStatus = OrderStatus.inProgress;
      } else if (_currentJobStatus == OrderStatus.inProgress) {
        _currentJobStatus = OrderStatus.completed;
      }
    });

    if (_currentJobStatus == OrderStatus.completed) {
      _showCompletionDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    final codeDisplay = widget.order.orderCode ?? 'ORD-1001';

    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: BlackstoneTheme.textPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tugas Aktif #$codeDisplay',
              style: const TextStyle(color: BlackstoneTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Customer ID: ${widget.order.customerId}',
              style: const TextStyle(color: BlackstoneTheme.primaryGold, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Status Tracker Step Header
            _buildStatusHeader(),

            const SizedBox(height: 20),

            // 2. Customer Detail & Location Card
            _buildCustomerLocationCard(),

            const SizedBox(height: 20),

            // 3. Service Details & Price Breakdown
            _buildServiceDetailsCard(),

            const SizedBox(height: 30),

            // 4. Primary Action Button (Next Step)
            if (_currentJobStatus != OrderStatus.completed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _nextStep,
                  icon: Icon(_getActionButtonIcon(), color: BlackstoneTheme.background),
                  label: Text(
                    _getActionButtonText(),
                    style: const TextStyle(color: BlackstoneTheme.background, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BlackstoneTheme.primaryGold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    String title;
    String subtitle;
    Color color;

    switch (_currentJobStatus) {
      case OrderStatus.confirmed:
        title = 'Siap Berangkat';
        subtitle = 'Segera menuju ke lokasi pelanggan.';
        color = BlackstoneTheme.primaryGold;
        break;
      case OrderStatus.onTheWay:
        title = 'Dalam Perjalanan';
        subtitle = 'Gunakan GPS untuk membantu navigasi.';
        color = Colors.lightBlueAccent;
        break;
      case OrderStatus.inProgress:
        title = 'Sedang Memangkas';
        subtitle = 'Berikan pelayanan pangkas rambut terbaik Anda.';
        color = BlackstoneTheme.success;
        break;
      case OrderStatus.completed:
        title = 'Tugas Selesai';
        subtitle = 'Pembayaran telah dikonfirmasi.';
        color = BlackstoneTheme.success;
        break;
      default:
        title = 'Tugas Aktif';
        subtitle = '';
        color = BlackstoneTheme.primaryGold;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle),
            child: Icon(Icons.work_outline_rounded, color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerLocationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Informasi Pelanggan', style: TextStyle(color: BlackstoneTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.directions_outlined, color: BlackstoneTheme.primaryGold),
                onPressed: () {
                  Get.snackbar(
                    'Navigasi Peta',
                    'Membuka Google Maps ke alamat pelanggan...',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: BlackstoneTheme.surfaceCard,
                    colorText: BlackstoneTheme.textPrimary,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Customer #${widget.order.customerId}', style: const TextStyle(color: BlackstoneTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: BlackstoneTheme.textSecondary, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.order.deliveryAddress ?? 'Jl. Senopati No. 42, Kebayoran Baru, Jakarta Selatan',
                  style: const TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.phone_outlined, color: BlackstoneTheme.success, size: 18),
                  label: const Text('Telepon', style: TextStyle(color: BlackstoneTheme.success)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: BlackstoneTheme.success),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.chat_bubble_outline_rounded, color: BlackstoneTheme.primaryGold, size: 18),
                  label: const Text('Chat', style: TextStyle(color: BlackstoneTheme.primaryGold)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: BlackstoneTheme.primaryGold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rincian Layanan', style: TextStyle(color: BlackstoneTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...widget.order.services.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.name, style: const TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 13)),
                  Text('Rp ${s.price.toStringAsFixed(0)}', style: const TextStyle(color: BlackstoneTheme.textPrimary, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const Divider(color: BlackstoneTheme.borderSubtle, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Metode Bayar:', style: TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 13)),
              Text(widget.order.paymentMethod.label, style: const TextStyle(color: BlackstoneTheme.primaryGold, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Diterima:', style: TextStyle(color: BlackstoneTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
              Text('Rp ${widget.order.totalAmount.toStringAsFixed(0)}', style: const TextStyle(color: BlackstoneTheme.primaryGold, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getActionButtonIcon() {
    switch (_currentJobStatus) {
      case OrderStatus.confirmed:
        return Icons.two_wheeler_rounded;
      case OrderStatus.onTheWay:
        return Icons.content_cut_rounded;
      case OrderStatus.inProgress:
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.check;
    }
  }

  String _getActionButtonText() {
    switch (_currentJobStatus) {
      case OrderStatus.confirmed:
        return 'Mulai Perjalanan (On The Way)';
      case OrderStatus.onTheWay:
        return 'Tiba & Mulai Memangkas';
      case OrderStatus.inProgress:
        return 'Selesaikan Pangkas & Terima Bayar';
      default:
        return 'Selesai';
    }
  }

  void _showCompletionDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.stars_rounded, color: BlackstoneTheme.primaryGold, size: 48),
            SizedBox(height: 12),
            Text('Pangkas Selesai!', style: TextStyle(color: BlackstoneTheme.textPrimary, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Selamat! Layanan untuk Customer #${widget.order.customerId} telah selesai. Saldo sebesar Rp ${widget.order.totalAmount.toStringAsFixed(0)} telah ditambahkan ke dompet Anda.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 13),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Get.offAll(() => const BarberHomeScreen());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BlackstoneTheme.primaryGold,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Kembali ke Beranda Barber', style: TextStyle(color: BlackstoneTheme.background, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
}
