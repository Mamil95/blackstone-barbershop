import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/theme.dart';
import '../../config/map_styles.dart';
import '../../config/constants.dart';
import '../../controllers/map_controller.dart';
import '../../models/barber_location_model.dart';
import '../../widgets/demo_map_fallback.dart';
import '../../widgets/location_drawer.dart';
import 'ai_scanner_screen.dart';
import 'booking_service_screen.dart';
import 'home_service_booking_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen>
    with SingleTickerProviderStateMixin {
  late final MapController _mapCtrl;
  late final AnimationController _pulseAnimCtrl;
  bool _mapFailed = false;

  final LatLng _center = const LatLng(
    AppConstants.defaultLat,
    AppConstants.defaultLng,
  );

  Future<void> _openGoogleMaps(LatLng target) async {
    final label = 'Blackstone Barbershop - Sudirman';
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${target.latitude},${target.longitude}',
    );
    final fallback = Uri.parse(
      'geo:${target.latitude},${target.longitude}?q=${target.latitude},${target.longitude}($label)',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!await launchUrl(fallback, mode: LaunchMode.externalApplication) &&
          mounted) {
        Get.snackbar(
          'Peta tidak dapat dibuka',
          'Tidak ada aplikasi peta yang tersedia di perangkat ini.',
          backgroundColor: BlackstoneTheme.surfaceElevated,
          colorText: BlackstoneTheme.textPrimary,
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _mapCtrl = Get.put(MapController());
    _pulseAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseAnimCtrl.dispose();
    super.dispose();
  }

  void _showLocationDrawer(BarberLocation location) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => LocationDrawer(
        location: location,
        onBarberSelected: () {
          Navigator.pop(context); // close drawer
          _navigateToBooking(location);
        },
      ),
    );
  }

  void _navigateToBooking(BarberLocation location) {
    final selectedBarber = _mapCtrl.selectedBarber.value;
    if (selectedBarber == null) return;

    Get.to(
      () => BookingServiceScreen(
        location: location,
        barber: selectedBarber,
      ),
      transition: Transition.rightToLeftWithFade,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      body: Stack(
        children: [
          // ── 1. Google Maps Dark Theme ──
          if (kIsWeb || _mapFailed)
            DemoMapFallback(
              title: 'Sudirman, Jakarta',
              subtitle: _mapFailed
                  ? 'Peta Google Maps gagal dimuat. Periksa API key / Play Services.'
                  : 'Peta tidak tersedia di web. Lokasi ditampilkan di kartu.',
              onOpenGoogleMaps: () => _openGoogleMaps(_center),
            )
          else
            Obx(() => GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _center,
                    zoom: 14.8,
                  ),
                  style: MapStyles.darkMapStyle,
                  onMapCreated: (controller) {
                    _mapCtrl.mapController = controller;
                    _mapFailed = false;
                  },
                  markers: _mapCtrl.markers.toSet(),
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: false,
                  myLocationEnabled: false,
                  onTap: (_) => _mapCtrl.clearSelection(),
                )),

          // ── 2. Top Header Overlay: Location + Search ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: BlackstoneTheme.primaryGold.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.near_me,
                                color: BlackstoneTheme.primaryGold, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'LOCATION',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: BlackstoneTheme.textMuted,
                                ),
                              ),
                              Text(
                                'Sudirman, Jakarta',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: BlackstoneTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // User Avatar
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: BlackstoneTheme.primaryGold.withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=100&q=80',
                            width: 38,
                            height: 38,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person,
                              color: BlackstoneTheme.textMuted,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Search Bar
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BlackstoneTheme.borderSubtle),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.search,
                            color: BlackstoneTheme.textSecondary, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Cari barbershop terdekat...',
                            style: TextStyle(
                              fontSize: 13,
                              color: BlackstoneTheme.textMuted,
                            ),
                          ),
                        ),
                        Icon(Icons.tune,
                            color: BlackstoneTheme.textSecondary, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 3. Bottom: Service Type Picker + Location Quick Cards ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    BlackstoneTheme.background.withValues(alpha: 0.7),
                    BlackstoneTheme.background,
                  ],
                  stops: const [0.0, 0.3, 1.0],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Quick Location Cards (horizontal scroll)
                  Obx(() {
                    if (_mapCtrl.isLoading.value) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                            color: BlackstoneTheme.primaryGold,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    }
                    return SizedBox(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _mapCtrl.locations.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final loc = _mapCtrl.locations[index];
                          return _LocationQuickCard(
                            location: loc,
                            onTap: () {
                              _mapCtrl.selectLocation(loc);
                              _mapCtrl.animateTo(
                                LatLng(loc.latitude, loc.longitude),
                                zoom: 16.0,
                              );
                              _showLocationDrawer(loc);
                            },
                          );
                        },
                      ),
                    );
                  }),

                  const SizedBox(height: 16),

                  // Service Type Buttons
                  const Text(
                    'Pilih Layanan Utama',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Pangkas Di Tempat
                      Expanded(
                        child: _ServiceTypeCard(
                          icon: Icons.chair,
                          title: 'Pangkas',
                          subtitle: 'Di Tempat',
                          isSelected: false,
                          onTap: () {
                            if (_mapCtrl.locations.isNotEmpty) {
                              final loc = _mapCtrl.locations.first;
                              _mapCtrl.selectLocation(loc);
                              _mapCtrl.animateTo(
                                LatLng(loc.latitude, loc.longitude),
                                zoom: 16.0,
                              );
                              _showLocationDrawer(loc);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Home Service
                      Expanded(
                        child: _ServiceTypeCard(
                          icon: Icons.home_work_outlined,
                          title: 'Home',
                          subtitle: 'Service',
                          isSelected: true,
                          onTap: () {
                            Get.to(() => const HomeServiceBookingScreen());
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── 4. FAB: AI Face Scan ──
          Positioned(
            right: 20,
            bottom: 260,
            child: _buildAiFab(),
          ),
        ],
      ),
    );
  }

  Widget _buildAiFab() {
    return AnimatedBuilder(
      animation: _pulseAnimCtrl,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: BlackstoneTheme.primaryGold
                    .withValues(alpha: 0.3 + (_pulseAnimCtrl.value * 0.2)),
                blurRadius: 12 + (_pulseAnimCtrl.value * 6),
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Material(
        color: BlackstoneTheme.primaryGold,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Get.to(() => const AiScannerScreen()),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.face_retouching_natural, color: Colors.black, size: 20),
                SizedBox(width: 8),
                Text(
                  'AI Scan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick Location Card — ditampilkan horizontal di bagian bawah peta
class _LocationQuickCard extends StatelessWidget {
  final BarberLocation location;
  final VoidCallback onTap;

  const _LocationQuickCard({
    required this.location,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BlackstoneTheme.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: BlackstoneTheme.primaryGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    location.locationType == LocationType.barbershop
                        ? Icons.storefront
                        : Icons.pin_drop,
                    color: BlackstoneTheme.primaryGold,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    location.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: location.hasAvailableBarber
                            ? BlackstoneTheme.success
                            : Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      location.availabilitySummary,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: BlackstoneTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${location.distanceKm} km',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: BlackstoneTheme.primaryGold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Service type selector card (Pangkas di Tempat / Home Service)
class _ServiceTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _ServiceTypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: isSelected
              ? BlackstoneTheme.primaryGold
              : BlackstoneTheme.surfaceCard.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? BlackstoneTheme.primaryGold
                : BlackstoneTheme.borderSubtle,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: BlackstoneTheme.primaryGold.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.black : BlackstoneTheme.primaryGold,
              size: 26,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isSelected ? Colors.black : BlackstoneTheme.textPrimary,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? Colors.black87 : BlackstoneTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}