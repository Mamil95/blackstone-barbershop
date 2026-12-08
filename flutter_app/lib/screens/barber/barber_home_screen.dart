import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/booking_controller.dart';
import '../../models/barber_location_model.dart';
import '../../models/booking_order_model.dart';
import 'barber_active_job_screen.dart';

/// Screen utama untuk aplikasi Mitra Barber (Barber Partner App).
/// Memungkinkan barber mengelola status ketersediaan (Senggang, Sedang Pangkas, Libur),
/// serta melihat pesanan masuk & pesanan aktif.
class BarberHomeScreen extends StatefulWidget {
  const BarberHomeScreen({super.key});

  @override
  State<BarberHomeScreen> createState() => _BarberHomeScreenState();
}

class _BarberHomeScreenState extends State<BarberHomeScreen> {
  // Mock status barber aktif
  BarberAvailability _availability = BarberAvailability.available;

  // Mock statistik performa barber hari ini
  final int _completedToday = 5;
  final double _earningsToday = 350000;
  final double _rating = 4.9;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: BlackstoneTheme.primaryGold, width: 2),
                image: const DecorationImage(
                  image: NetworkImage(
                      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rizky Barber',
                  style: TextStyle(
                      color: BlackstoneTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'Posko Sudirman Central',
                  style: TextStyle(
                      color: BlackstoneTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: BlackstoneTheme.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Status Switcher Card (🟢 Senggang / 🔴 Sedang Pangkas / ⚫ Libur)
            _buildStatusSwitcherCard(),

            const SizedBox(height: 20),

            // 2. Performance Summary Card (Earnings, Cuts, Rating)
            _buildPerformanceCard(),

            const SizedBox(height: 24),

            // 3. Section Title & Incoming Order Alert Banner
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pesanan Masuk',
                  style: TextStyle(
                      color: BlackstoneTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                          radius: 4, backgroundColor: BlackstoneTheme.success),
                      SizedBox(width: 6),
                      Text(
                        '1 Pesanan Baru',
                        style: TextStyle(
                            color: BlackstoneTheme.success,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 4. Incoming Order Card (Barber menerima atau menolak)
            _buildIncomingOrderCard(),

            const SizedBox(height: 24),

            // 5. Active Jobs / Schedule Today
            const Text(
              'Jadwal Hari Ini',
              style: TextStyle(
                  color: BlackstoneTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildJobScheduleCard(
              customerName: 'Budi Santoso',
              serviceType: 'Gentleman Cut + Hair Tonic',
              time: '14:30 WIB',
              bookingType: 'Pangkas di Tempat',
              status: 'Selesai',
              isCompleted: true,
            ),
            const SizedBox(height: 10),
            _buildJobScheduleCard(
              customerName: 'Deni Permana',
              serviceType: 'Blackstone Signature Cut',
              time: '16:00 WIB',
              bookingType: 'Home Service',
              status: 'Mendatang',
              isCompleted: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSwitcherCard() {
    Color cardBorder;
    Color statusColor;
    String statusTitle;
    String statusDesc;

    switch (_availability) {
      case BarberAvailability.available:
        cardBorder = BlackstoneTheme.success;
        statusColor = BlackstoneTheme.success;
        statusTitle = 'SIAP MENERIMA ORDERS (SENGGANG)';
        statusDesc = 'Anda akan mendapatkan pesanan dari pelanggan terdekat.';
        break;
      case BarberAvailability.busy:
        cardBorder = BlackstoneTheme.error;
        statusColor = BlackstoneTheme.error;
        statusTitle = 'SEDANG MELAYANI (BUSY)';
        statusDesc = 'Pesanan baru akan ditunda sementara hingga Anda selesai.';
        break;
      case BarberAvailability.off:
        cardBorder = BlackstoneTheme.textSecondary;
        statusColor = BlackstoneTheme.textSecondary;
        statusTitle = 'SEDANG ISTIRAHAT / OFF';
        statusDesc = 'Anda tidak akan menerima pesanan masuk saat ini.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.1),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: statusColor.withValues(alpha: 0.6),
                            blurRadius: 6,
                            spreadRadius: 1),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    statusTitle,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Switch(
                value: _availability == BarberAvailability.available,
                onChanged: (val) {
                  setState(() {
                    _availability = val
                        ? BarberAvailability.available
                        : BarberAvailability.off;
                  });
                },
                activeThumbColor: BlackstoneTheme.primaryGold,
                activeTrackColor:
                    BlackstoneTheme.primaryGold.withValues(alpha: 0.3),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(statusDesc,
              style: const TextStyle(
                  color: BlackstoneTheme.textSecondary, fontSize: 12)),
          const Divider(color: BlackstoneTheme.borderSubtle, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusOptionButton(
                label: '🟢 Senggang',
                isSelected: _availability == BarberAvailability.available,
                color: BlackstoneTheme.success,
                onTap: () => setState(
                    () => _availability = BarberAvailability.available),
              ),
              _buildStatusOptionButton(
                label: '🔴 Sedang Pangkas',
                isSelected: _availability == BarberAvailability.busy,
                color: BlackstoneTheme.error,
                onTap: () =>
                    setState(() => _availability = BarberAvailability.busy),
              ),
              _buildStatusOptionButton(
                label: '⚫ Off / Libur',
                isSelected: _availability == BarberAvailability.off,
                color: BlackstoneTheme.textSecondary,
                onTap: () =>
                    setState(() => _availability = BarberAvailability.off),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusOptionButton({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.2)
              : BlackstoneTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : BlackstoneTheme.borderSubtle,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : BlackstoneTheme.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPerformanceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn(
              'Pendapatan Hari Ini',
              'Rp ${_earningsToday.toStringAsFixed(0)}',
              BlackstoneTheme.primaryGold),
          Container(width: 1, height: 40, color: BlackstoneTheme.borderSubtle),
          _buildStatColumn('Selesai', '$_completedToday Pangkas',
              BlackstoneTheme.textPrimary),
          Container(width: 1, height: 40, color: BlackstoneTheme.borderSubtle),
          _buildStatColumn('Rating', '⭐ $_rating', BlackstoneTheme.success),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: BlackstoneTheme.textSecondary, fontSize: 11)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
              color: color, fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildIncomingOrderCard() {
    final bookingCtrl = Get.isRegistered<BookingController>() ? Get.find<BookingController>() : null;

    return Obx(() {
      final liveOrder = bookingCtrl?.activeOrder.value;

      final customerName = liveOrder?.deliveryAddress != null 
          ? 'Customer #${liveOrder!.customerId}' 
          : 'Siska Amelia';
      final serviceInfo = liveOrder != null && liveOrder.services.isNotEmpty
          ? liveOrder.services.map((s) => s.name).join(' + ')
          : 'Blackstone Signature Cut + Grooming';
      final addressInfo = liveOrder?.deliveryAddress ?? 'Apartemen Sudirman Tower, Lantai 12B';
      final bookingTypeTag = liveOrder != null
          ? (liveOrder.bookingType == BookingType.homeService ? '🏠 HOME SERVICE' : '🪑 IN-STORE')
          : '🏠 HOME SERVICE';

      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: BlackstoneTheme.primaryGold, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: BlackstoneTheme.primaryGold.withValues(alpha: 0.15),
              blurRadius: 16,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.primaryGold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    bookingTypeTag,
                    style: const TextStyle(
                        color: BlackstoneTheme.primaryGold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  liveOrder != null ? 'Rp ${liveOrder.totalAmount.toStringAsFixed(0)}' : 'Jarak: 1.8 Km',
                  style: const TextStyle(
                      color: BlackstoneTheme.primaryGold, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              customerName,
              style: const TextStyle(
                  color: BlackstoneTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Layanan: $serviceInfo',
              style:
                  const TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'Alamat: $addressInfo',
              style: const TextStyle(
                  color: BlackstoneTheme.textSecondary,
                  fontSize: 12,
                  fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (bookingCtrl != null) {
                        bookingCtrl.activeOrder.value = null;
                      }
                      Get.snackbar(
                        'Pesanan Ditolak',
                        'Pesanan dialihkan ke barber lain.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: BlackstoneTheme.error,
                        colorText: Colors.white,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: BlackstoneTheme.error),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Tolak',
                        style: TextStyle(
                            color: BlackstoneTheme.error,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.snackbar(
                        'Pesanan Diterima!',
                        'Menuju ke layar tugas aktif...',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: BlackstoneTheme.success,
                        colorText: BlackstoneTheme.background,
                      );

                      final targetOrder = liveOrder ?? BookingOrder(
                        customerId: 2,
                        barberId: 1,
                        barberName: 'Rizky Barber',
                        locationId: 1,
                        locationName: 'Posko Sudirman Central',
                        bookingType: BookingType.homeService,
                        totalAmount: 177000,
                        deliveryAddress: 'Apartemen Sudirman Tower, 12B',
                      );

                      Get.to(() => BarberActiveJobScreen(order: targetOrder));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BlackstoneTheme.primaryGold,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Terima Pesanan',
                        style: TextStyle(
                            color: BlackstoneTheme.background,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildJobScheduleCard({
    required String customerName,
    required String serviceType,
    required String time,
    required String bookingType,
    required String status,
    required bool isCompleted,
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isCompleted
                  ? BlackstoneTheme.success.withValues(alpha: 0.15)
                  : BlackstoneTheme.primaryGold.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check : Icons.access_time_rounded,
              color: isCompleted
                  ? BlackstoneTheme.success
                  : BlackstoneTheme.primaryGold,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customerName,
                    style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(serviceType,
                    style: const TextStyle(
                        color: BlackstoneTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time,
                  style: const TextStyle(
                      color: BlackstoneTheme.primaryGold,
                      fontSize: 13,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(bookingType,
                  style: const TextStyle(
                      color: BlackstoneTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
