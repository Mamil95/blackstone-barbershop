import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../models/barber_location_model.dart';
import '../../controllers/map_controller.dart';

/// Bottom Sheet / Drawer yang tampil saat pelanggan mengklik pin marker di peta.
/// Menampilkan info lokasi + daftar barber beserta status real-time mereka.
class LocationDrawer extends StatelessWidget {
  final BarberLocation location;
  final VoidCallback onBarberSelected;

  const LocationDrawer({
    super.key,
    required this.location,
    required this.onBarberSelected,
  });

  @override
  Widget build(BuildContext context) {
    final mapCtrl = Get.find<MapController>();

    return Container(
      decoration: const BoxDecoration(
        color: BlackstoneTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: BlackstoneTheme.borderSubtle, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag Handle ──
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: BlackstoneTheme.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // ── Location Header ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.primaryGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    location.locationType == LocationType.barbershop
                        ? Icons.storefront
                        : location.locationType == LocationType.posko
                            ? Icons.pin_drop
                            : Icons.home_work,
                    color: BlackstoneTheme.primaryGold,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                // Location info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: BlackstoneTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        location.address,
                        style: const TextStyle(
                          fontSize: 11,
                          color: BlackstoneTheme.textSecondary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Distance chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.near_me, color: BlackstoneTheme.primaryGold, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${location.distanceKm} km',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: BlackstoneTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ── Availability Summary Bar ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: location.hasAvailableBarber
                    ? BlackstoneTheme.success.withValues(alpha: 0.1)
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: location.hasAvailableBarber
                      ? BlackstoneTheme.success.withValues(alpha: 0.3)
                      : Colors.red.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    location.hasAvailableBarber ? Icons.check_circle : Icons.cancel,
                    color: location.hasAvailableBarber ? BlackstoneTheme.success : Colors.red,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    location.hasAvailableBarber
                        ? '${location.availableCount} barber senggang dari ${location.totalStaff} orang'
                        : 'Semua barber sedang tidak tersedia',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: location.hasAvailableBarber ? BlackstoneTheme.success : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Section Title: Daftar Barber ──
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'PILIH BARBER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: BlackstoneTheme.primaryGold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ── Staff List ──
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.35,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: location.staff.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final barber = location.staff[index];
                return _BarberStaffTile(
                  barber: barber,
                  onTap: () {
                    mapCtrl.selectBarber(barber);
                    if (barber.availability.isSelectable) {
                      onBarberSelected();
                    }
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// Tile untuk setiap barber staff di dalam drawer
class _BarberStaffTile extends StatelessWidget {
  final BarberStaff barber;
  final VoidCallback onTap;

  const _BarberStaffTile({
    required this.barber,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelectable = barber.availability.isSelectable;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelectable
                ? BlackstoneTheme.borderSubtle
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Opacity(
          opacity: isSelectable ? 1.0 : 0.5,
          child: Row(
            children: [
              // Avatar + Status dot
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      barber.avatarUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.person, color: BlackstoneTheme.textMuted),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _statusColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: BlackstoneTheme.surfaceCard, width: 2),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 14),

              // Name, title, rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            barber.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: BlackstoneTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• ${barber.experienceYears}y',
                          style: const TextStyle(
                            fontSize: 11,
                            color: BlackstoneTheme.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      barber.title,
                      style: const TextStyle(
                        fontSize: 11,
                        color: BlackstoneTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: BlackstoneTheme.primaryGold, size: 13),
                        const SizedBox(width: 3),
                        Text(
                          '${barber.rating}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: BlackstoneTheme.primaryGold,
                          ),
                        ),
                        Text(
                          ' (${barber.totalReviews})',
                          style: const TextStyle(
                            fontSize: 10,
                            color: BlackstoneTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Status Badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _StatusBadge(availability: barber.availability),
                  if (barber.currentServiceInfo != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      barber.currentServiceInfo!,
                      style: const TextStyle(
                        fontSize: 9,
                        color: BlackstoneTheme.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (isSelectable) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: BlackstoneTheme.primaryGold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'PILIH',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color get _statusColor {
    switch (barber.availability) {
      case BarberAvailability.available:
        return BlackstoneTheme.success;
      case BarberAvailability.busy:
        return Colors.redAccent;
      case BarberAvailability.off:
        return Colors.grey;
    }
  }
}

/// Badge kecil menampilkan status (Senggang / Sedang Pangkas / Libur)
class _StatusBadge extends StatelessWidget {
  final BarberAvailability availability;

  const _StatusBadge({required this.availability});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (availability) {
      case BarberAvailability.available:
        bgColor = BlackstoneTheme.success.withValues(alpha: 0.15);
        textColor = BlackstoneTheme.success;
        break;
      case BarberAvailability.busy:
        bgColor = Colors.redAccent.withValues(alpha: 0.15);
        textColor = Colors.redAccent;
        break;
      case BarberAvailability.off:
        bgColor = Colors.grey.withValues(alpha: 0.15);
        textColor = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        availability.label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}
