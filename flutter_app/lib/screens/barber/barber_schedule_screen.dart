import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/booking_controller.dart';
import 'order_detail_screen.dart';

class BarberScheduleScreen extends StatefulWidget {
  const BarberScheduleScreen({super.key});

  @override
  State<BarberScheduleScreen> createState() => _BarberScheduleScreenState();
}

class _BarberScheduleScreenState extends State<BarberScheduleScreen> {
  int _selectedDay = 1; // 1 = Today 13

  final List<Map<String, dynamic>> _days = [
    {'day': 'MON', 'date': '12', 'isToday': false},
    {'day': 'TODAY', 'date': '13', 'isToday': true},
    {'day': 'WED', 'date': '14', 'isToday': false},
    {'day': 'THU', 'date': '15', 'isToday': false},
    {'day': 'FRI', 'date': '16', 'isToday': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.background,
        elevation: 0,
        title: const Text(
          'Jadwal',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            // 1. Horizontal Days Row
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _days.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = _days[index];
                  final isSelected = _selectedDay == index;

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = index),
                    child: Container(
                      width: 60,
                      decoration: BoxDecoration(
                        color: isSelected ? BlackstoneTheme.primaryGold : BlackstoneTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? BlackstoneTheme.primaryGold : BlackstoneTheme.borderSubtle,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item['day'],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.black : BlackstoneTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['date'],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.black : BlackstoneTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // 2. Schedule Timeline Slots with Integrated Booking
            Obx(() {
              final bookingCtrl = Get.isRegistered<BookingController>()
                  ? Get.find<BookingController>()
                  : Get.put(BookingController());
              final activeOrder = bookingCtrl.activeOrder.value;

              return Column(
                children: [
                  // Slot 10:30 (Order Masuk Customer / Default Active)
                  _buildSlotRow(
                    time: activeOrder?.scheduledTime ?? '10:30',
                    child: GestureDetector(
                      onTap: () => Get.to(() => const OrderDetailScreen()),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: BlackstoneTheme.success, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&q=80',
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeOrder != null ? 'Siska Amelia' : 'Siska Amelia (Home Service)',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    activeOrder != null
                                        ? '${activeOrder.services.first.name} • ${activeOrder.scheduledTime}'
                                        : 'Gentleman Cut & Pompadour • 10:30 WIB',
                                    style: const TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: BlackstoneTheme.success.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'AKTIF',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: BlackstoneTheme.success),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 14:00 Slot: Budi Santoso [IN-STORE]
                  _buildSlotRow(
                    time: '14:00',
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: BlackstoneTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: BlackstoneTheme.primaryGold.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&q=80',
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Budi Santoso',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Classic Cut • 14:30 - 15:00',
                                  style: TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: BlackstoneTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'IN-STORE',
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: BlackstoneTheme.primaryGold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 16),

            // 15:00 Slot: + TAMBAH JADWAL MANUAL
            _buildSlotRow(
              time: '15:00',
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: BlackstoneTheme.surfaceElevated.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: BlackstoneTheme.borderSubtle,
                    style: BorderStyle.solid,
                  ),
                ),
                child: const Center(
                  child: Text(
                    '+ TAMBAH JADWAL MANUAL',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: BlackstoneTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 16:00 Slot: Kevin Wijaya [HOME]
            _buildSlotRow(
              time: '16:00',
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BlackstoneTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BlackstoneTheme.primaryGold.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=100&q=80',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Kevin Wijaya',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Hair Coloring • 16:00 - 17:00',
                            style: TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'HOME',
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.blueAccent),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 17:00 Slot: SLOT TERTUTUP (BUKA SLOT)
            _buildSlotRow(
              time: '17:00',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: BlackstoneTheme.surfaceCard.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BlackstoneTheme.borderSubtle),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'SLOT TERTUTUP',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: BlackstoneTheme.textMuted),
                    ),
                    Text(
                      'BUKA SLOT',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: BlackstoneTheme.primaryGold),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotRow({required String time, required Widget child}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 44,
          child: Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BlackstoneTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: child),
      ],
    );
  }
}
