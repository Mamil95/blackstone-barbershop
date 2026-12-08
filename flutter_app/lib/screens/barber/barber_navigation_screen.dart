import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../config/theme.dart';
import '../../config/map_styles.dart';
import '../../controllers/tracking_controller.dart';
import '../../widgets/demo_map_fallback.dart';
import '../../widgets/swipe_slider.dart';

class BarberNavigationScreen extends StatefulWidget {
  const BarberNavigationScreen({super.key});

  @override
  State<BarberNavigationScreen> createState() => _BarberNavigationScreenState();
}

class _BarberNavigationScreenState extends State<BarberNavigationScreen> {
  final TrackingController trackingCtrl = Get.put(TrackingController());

  // Route Polyline Points (Simulating route in Sudirman Jakarta)
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _initRoutePolyline();
    // Start 10-second periodic GPS tracking
    trackingCtrl.startNavigation();
  }

  void _initRoutePolyline() {
    final List<LatLng> polylineCoordinates = [
      const LatLng(-6.215000, 106.820000), // Barber current
      const LatLng(-6.216200, 106.820500),
      const LatLng(-6.217500, 106.821200),
      const LatLng(-6.219000, 106.821800),
      const LatLng(-6.220500, 106.822000), // Destination
    ];

    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route_to_customer'),
        points: polylineCoordinates,
        color: BlackstoneTheme.primaryGold,
        width: 5,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      body: Stack(
        children: [
          // 1. Google Maps Dark Theme View
          if (kIsWeb)
            const DemoMapFallback(
              title: 'Apartemen Sudirman Tower',
              subtitle: 'Rute barber disimulasikan',
            )
          else
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(-6.217500, 106.821000),
                zoom: 15.8,
              ),
              style: MapStyles.darkMapStyle,
              onMapCreated: (controller) {
                trackingCtrl.onMapCreated(controller);
              },
              polylines: _polylines,
              markers: {
                // Barber Live Position Marker
                Marker(
                  markerId: const MarkerId('barber_marker'),
                  position: const LatLng(-6.215000, 106.820000),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueYellow,
                  ),
                ),
                // Customer Destination Marker
                Marker(
                  markerId: const MarkerId('destination_marker'),
                  position: const LatLng(-6.220500, 106.822000),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueOrange,
                  ),
                  infoWindow: const InfoWindow(
                    title: 'Apartemen Sudirman Tower',
                  ),
                ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),

          // 2. Destination Label on Map (as shown in page 7 mockup)
          Positioned(
            top: 140,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: BlackstoneTheme.primaryGold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'APARTEMEN SUDIRMAN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          // 3. Top Turn-by-Turn Card Overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: BlackstoneTheme.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: BlackstoneTheme.borderSubtle),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: BlackstoneTheme.textPrimary, size: 20),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Navigation Turn Box
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: BlackstoneTheme.surface.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: BlackstoneTheme.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          // Remaining minutes badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: BlackstoneTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Obx(() => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${trackingCtrl.remainingMinutes.value}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: BlackstoneTheme.primaryGold,
                                      ),
                                    ),
                                    const Text(
                                      'MIN',
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w800,
                                        color: BlackstoneTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                )),
                          ),
                          const SizedBox(width: 12),
                          // Turn instruction
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'NEXT TURN',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: BlackstoneTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Obx(() => Text(
                                      '${trackingCtrl.nextTurnDistanceMeters.value}m • ${trackingCtrl.nextTurnInstruction.value}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: BlackstoneTheme.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    )),
                              ],
                            ),
                          ),
                          const Icon(Icons.volume_up,
                              color: BlackstoneTheme.textSecondary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Bottom Sliding Arrival Card Overlay
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: const BoxDecoration(
                color: BlackstoneTheme.surface,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                border: Border(
                    top: BorderSide(color: BlackstoneTheme.borderSubtle)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar indicator
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: BlackstoneTheme.textMuted.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Customer Row
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=120&q=80',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Obx(() => Text(
                                    trackingCtrl.customerName.value,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: BlackstoneTheme.textPrimary,
                                    ),
                                  )),
                              const SizedBox(height: 2),
                              Obx(() => Text(
                                    'Arriving at 14:15 • ${trackingCtrl.distanceKm.value} km away',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: BlackstoneTheme.textSecondary,
                                    ),
                                  )),
                            ],
                          ),
                        ),
                        // Chat Button
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: BlackstoneTheme.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.chat_bubble_outline,
                              color: BlackstoneTheme.primaryGold, size: 18),
                        ),
                        const SizedBox(width: 8),
                        // Call Button
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: BlackstoneTheme.primaryGold,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.phone,
                              color: Colors.black, size: 18),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Destination Address
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: BlackstoneTheme.primaryGold, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Obx(() => Text(
                                trackingCtrl.destinationAddress.value,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: BlackstoneTheme.textSecondary,
                                  height: 1.3,
                                ),
                              )),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Swipe To Confirm Arrival Slider: "GESER JIKA SUDAH TIBA >"
                    SwipeToConfirmSlider(
                      text: 'GESER JIKA SUDAH TIBA',
                      onConfirmed: () {
                        trackingCtrl.confirmArrival();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
