import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/booking_controller.dart';
import '../../widgets/barber_card.dart';
import '../../widgets/delivery_address_card.dart';
import '../../widgets/schedule_calendar_picker.dart';
import 'checkout_screen.dart';

class HomeServiceBookingScreen extends StatelessWidget {
  const HomeServiceBookingScreen({super.key});

  void _editAddress(BuildContext context, BookingController controller) {
    final titleController = TextEditingController(text: controller.addressTitle.value);
    final detailsController = TextEditingController(text: controller.addressDetails.value);
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Alamat layanan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Nama alamat'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Alamat lengkap'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              controller.addressTitle.value = titleController.text.trim();
              controller.addressDetails.value = detailsController.text.trim();
              Get.back();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ).whenComplete(() {
      titleController.dispose();
      detailsController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Ensure BookingController is initialized
    final controller = Get.put(BookingController());

    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BlackstoneTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Home Service Booking',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. DELIVERY ADDRESS SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'DELIVERY ADDRESS',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: BlackstoneTheme.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: () => _editAddress(context, controller),
                  child: const Text(
                    'Tambah / Edit',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: BlackstoneTheme.primaryGold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Obx(() => GestureDetector(
              onTap: () => _editAddress(context, controller),
              child: DeliveryAddressCard(
                title: controller.addressTitle.value.isEmpty
                    ? 'Alamat belum ditambahkan'
                    : controller.addressTitle.value,
                details: controller.addressDetails.value.isEmpty
                    ? 'Ketuk untuk menambahkan alamat lengkap.'
                    : controller.addressDetails.value,
                onEditTap: () => _editAddress(context, controller),
              ),
            )),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: BlackstoneTheme.primaryGold),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Alamat dikirim ke barber sebagai teks. ETA dan pelacakan peta aktif belum tersedia untuk pilot ini.',
                      style: TextStyle(color: BlackstoneTheme.textSecondary, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 2. SELECT SCHEDULE SECTION
            const Text(
              'SELECT SCHEDULE',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
                color: BlackstoneTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            const ScheduleCalendarPicker(),
            const SizedBox(height: 10),

            // Ringkasan tanggal booking (ringkas satu baris)
            Obx(() => Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_available,
                      size: 16, color: BlackstoneTheme.primaryGold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.selectedScheduleLabel,
                      style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    controller.selectedDayTag,
                    style: const TextStyle(
                      color: BlackstoneTheme.primaryGold,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            )),

            const SizedBox(height: 24),

            // 3. PROFESSIONAL BARBER SECTION
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'PROFESSIONAL BARBER',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                    color: BlackstoneTheme.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.snackbar('Daftar Barber', 'Membuka seluruh profil tukang cukur aktif');
                  },
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: BlackstoneTheme.primaryGold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() => BarberCard(
              barber: controller.selectedBarber.value,
              isRecommended: true,
            )),

            const SizedBox(height: 24),

            // 4. SERVICE DETAILS SECTION
            const Text(
              'SERVICE DETAILS',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
                color: BlackstoneTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: BlackstoneTheme.borderSubtle, width: 1),
              ),
              child: Column(
                children: [
                  // Item 1: Gentleman Cut
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.content_cut, color: BlackstoneTheme.primaryGold, size: 18),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gentleman Cut',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: BlackstoneTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '45 Minutes Service',
                              style: TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        'Rp 150.000',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: BlackstoneTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: BlackstoneTheme.borderSubtle, height: 1),
                  ),

                  // Item 2: Pompadour Styling (AI Recommendation)
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_fix_high, color: BlackstoneTheme.primaryGold, size: 18),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.selectedAiStyle.value?.name ?? 'Pompadour Styling',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: BlackstoneTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'AI Recommendation',
                              style: TextStyle(fontSize: 11, color: BlackstoneTheme.primaryGold),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Included',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: BlackstoneTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 100), // Spacing for floating bottom bar
          ],
        ),
      ),

      // 5. STICKY BOTTOM CHECKOUT ACTION BAR
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: BlackstoneTheme.surface,
          border: Border(
            top: BorderSide(color: BlackstoneTheme.borderSubtle, width: 1),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Price Total
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL PAYMENT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: BlackstoneTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Obx(() => Text(
                    controller.formatCurrency(controller.totalPayment),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textPrimary,
                    ),
                  )),
                ],
              ),

              const SizedBox(width: 20),

              // CTA Button "GO TO CHECKOUT >"
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.to(() => const CheckoutScreen());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BlackstoneTheme.primaryGold,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'GO TO CHECKOUT',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.chevron_right, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
