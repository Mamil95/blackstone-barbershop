import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/location_service.dart';

class TrackingController extends GetxController {
  final LocationTrackingService locationService = LocationTrackingService();

  // Navigation metrics matching screenshot page 7
  var remainingMinutes = 8.obs;
  var nextTurnDistanceMeters = 200.obs;
  var nextTurnInstruction = 'Turn Right to Jl. Sudirman'.obs;
  var distanceKm = 1.2.obs;
  var customerName = 'Siska Amelia'.obs;
  var destinationAddress = 'Apartemen Sudirman Tower, 12B\nJl. Jend. Sudirman No. 12, Jakarta'.obs;
  var isArrived = false.obs;

  // Active Barber & Order ID
  var activeOrderId = 1.obs;
  var activeBarberId = 1.obs;

  // Current GPS Position
  var currentPosition = const LatLng(-6.216000, 106.820500).obs;
  var destinationPosition = const LatLng(-6.220500, 106.822000).obs;

  GoogleMapController? mapController;

  @override
  void onInit() {
    super.onInit();
    // Connect location service callback to reactive state
    locationService.onLocationUpdate = (newPos, dist, eta, status) {
      currentPosition.value = newPos;
      distanceKm.value = dist;
      remainingMinutes.value = eta;
      if (eta <= 0 || dist < 0.05) {
        isArrived.value = true;
      }
    };
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  /// Start 10-second periodic GPS tracking when Barber taps "Mulai Navigasi"
  void startNavigation() {
    locationService.startBarberNavigationTracking(
      orderId: activeOrderId.value,
      barberId: activeBarberId.value,
      destinationLat: destinationPosition.value.latitude,
      destinationLng: destinationPosition.value.longitude,
    );
  }

  /// Slide-to-confirm when Barber reaches customer location
  void confirmArrival() {
    isArrived.value = true;
    locationService.stopBarberNavigationTracking();
    Get.snackbar(
      'Tiba di Lokasi',
      'Anda telah tiba di Apartemen Sudirman Tower. Silakan temui pelanggan.',
      snackPosition: SnackPosition.TOP,
    );
  }

  @override
  void onClose() {
    locationService.stopBarberNavigationTracking();
    super.onClose();
  }
}
