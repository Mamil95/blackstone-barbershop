import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../config/theme.dart';
import '../controllers/booking_controller.dart';

class ScheduleCalendarPicker extends StatelessWidget {
  const ScheduleCalendarPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BookingController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Horizontal Calendar Days Row
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: controller.calendarDays.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final day = controller.calendarDays[index];
              return Obx(() {
                final isSelected = controller.selectedDayIndex.value == index;
                return GestureDetector(
                  onTap: () => controller.selectDay(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 58,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? BlackstoneTheme.primaryGold : BlackstoneTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? BlackstoneTheme.primaryGold : BlackstoneTheme.borderSubtle,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          day.dayName.length > 8
                              ? '${day.dayName.substring(0, 6)}..'
                              : day.dayName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.black : BlackstoneTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          day.dateNumber,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? Colors.black : BlackstoneTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          day.month,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.black.withValues(alpha: 0.8)
                                : BlackstoneTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),

        const SizedBox(height: 14),

        // Time Slots Chips Row
        Obx(() {
          if (controller.timeSlots.isEmpty) {
            return const SizedBox(
              height: 38,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Jadwal belum tersedia. Periksa koneksi lalu pilih tanggal kembali.',
                  style: TextStyle(fontSize: 11, color: BlackstoneTheme.textMuted),
                ),
              ),
            );
          }
          return SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.timeSlots.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final slot = controller.timeSlots[index];
                return Obx(() {
                  final isSelected = controller.selectedTimeIndex.value == index;
                  return GestureDetector(
                    onTap: () => controller.selectTime(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? BlackstoneTheme.primaryGold : BlackstoneTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? BlackstoneTheme.primaryGold : BlackstoneTheme.borderSubtle,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          slot.time,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.black : BlackstoneTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          );
        }),
      ],
    );
  }
}
