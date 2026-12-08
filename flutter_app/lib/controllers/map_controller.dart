import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/barber_location_model.dart';
import '../services/mock_location_api_service.dart';

/// Controller untuk mengelola state peta pelanggan dan interaksi marker lokasi
class MapController extends GetxController {
  final MockLocationApiService _apiService = MockLocationApiService();

  /// Daftar semua lokasi barbershop/posko yang ditampilkan di peta
  final locations = <BarberLocation>[].obs;

  /// Lokasi yang sedang dipilih (saat marker di-tap)
  final Rx<BarberLocation?> selectedLocation = Rx<BarberLocation?>(null);

  /// Barber staff yang dipilih customer dari drawer
  final Rx<BarberStaff?> selectedBarber = Rx<BarberStaff?>(null);

  /// Loading state
  final isLoading = true.obs;

  /// Set of Google Map markers
  final markers = <Marker>{}.obs;

  /// Google Map controller ref
  GoogleMapController? mapController;

  @override
  void onInit() {
    super.onInit();
    loadLocations();
  }

  /// Fetch semua lokasi dari API dan generate markers
  Future<void> loadLocations() async {
    isLoading.value = true;
    try {
      final result = await _apiService.getLocations();
      locations.assignAll(result);
      _buildMarkers();
    } catch (e) {
      debugPrint('[MapController] Error loading locations: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Build Google Map markers dari data lokasi
  void _buildMarkers() {
    final Set<Marker> newMarkers = {};

    for (final location in locations) {
      newMarkers.add(
        Marker(
          markerId: MarkerId('loc_${location.id}'),
          position: LatLng(location.latitude, location.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            location.hasAvailableBarber
                ? BitmapDescriptor.hueOrange // Gold-ish for available
                : BitmapDescriptor.hueRed, // Red for all busy/off
          ),
          infoWindow: InfoWindow(
            title: location.name,
            snippet:
                '${location.availabilitySummary} • ${location.distanceKm} km',
          ),
          onTap: () => selectLocation(location),
        ),
      );
    }

    markers
      ..clear()
      ..addAll(newMarkers);
  }

  /// Dipanggil saat user tap marker di peta → buka drawer
  void selectLocation(BarberLocation location) {
    selectedLocation.value = location;
    selectedBarber.value = null; // Reset pilihan barber sebelumnya
    debugPrint(
        '[MapController] Selected: ${location.name} (${location.availabilitySummary})');
  }

  /// Dipanggil saat user memilih barber dari drawer
  void selectBarber(BarberStaff barber) {
    if (!barber.availability.isSelectable) {
      Get.snackbar(
        'Barber Tidak Tersedia',
        '${barber.name} sedang ${barber.availability.label.toLowerCase()}. Silakan pilih barber lain.',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      return;
    }
    selectedBarber.value = barber;
    debugPrint('[MapController] Barber selected: ${barber.name}');
  }

  /// Reset selection
  void clearSelection() {
    selectedLocation.value = null;
    selectedBarber.value = null;
  }

  /// Animate camera ke posisi tertentu
  void animateTo(LatLng target, {double zoom = 16.0}) {
    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: zoom),
      ),
    );
  }
}
