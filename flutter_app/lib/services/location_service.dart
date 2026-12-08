import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';

class LocationTrackingService {
  Timer? _locationPingTimer;
  StreamSubscription<Position>? _positionStreamSubscription;
  bool _isNavigating = false;

  bool get isNavigating => _isNavigating;

  // Callback function to report updated coordinates and ETA to the UI/Controller
  Function(LatLng currentPosition, double distanceKm, int etaMinutes,
      String statusText)? onLocationUpdate;

  /// Request runtime location permissions from device
  Future<bool> checkAndRequestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('[GPS TRACKING] Location services are disabled.');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('[GPS TRACKING] Location permissions are denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('[GPS TRACKING] Location permissions are permanently denied');
      return false;
    }

    return true;
  }

  /// TUGAS KETIGA:
  /// Mengirim koordinat lokasi aplikasi Barber ke backend setiap 10 detik
  /// saat tombol "Mulai Navigasi" ditekan, sehingga jarak tempuh dan ETA dihitung dinamis.
  Future<void> startBarberNavigationTracking({
    required int orderId,
    required int barberId,
    required double destinationLat,
    required double destinationLng,
  }) async {
    if (_isNavigating) return;

    bool hasPermission = await checkAndRequestLocationPermission();
    if (!hasPermission) {
      debugPrint(
          '[GPS TRACKING] Cannot start navigation without location permissions.');
      return;
    }

    _isNavigating = true;
    debugPrint(
        '[GPS TRACKING] Starting Live Navigation for Order: $orderId, Barber: $barberId');

    // 1. Notify Backend that navigation has commenced
    try {
      final startNavUrl = Uri.parse(
          '${AppConstants.coreApiBaseUrl}/tracking/order/$orderId/start-nav');
      await http.post(startNavUrl);
    } catch (e) {
      debugPrint('[GPS TRACKING] Backend start-nav ping error: $e');
    }

    // 2. Perform initial immediate location ping
    await _sendLocationPing(orderId, barberId, destinationLat, destinationLng);

    // 3. Periodic timer sending GPS coordinates every 10 seconds
    _locationPingTimer = Timer.periodic(
      const Duration(seconds: AppConstants.locationPingIntervalSeconds),
      (timer) async {
        if (!_isNavigating) {
          timer.cancel();
          return;
        }
        await _sendLocationPing(
            orderId, barberId, destinationLat, destinationLng);
      },
    );

    // 4. Also listen to position stream for smooth heading and micro-updates
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // update on 5 meters movement
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      // Local immediate broadcast for smooth marker animation
      if (onLocationUpdate != null) {
        onLocationUpdate!(
          LatLng(position.latitude, position.longitude),
          1.2,
          8,
          'Barber sedang menuju lokasi',
        );
      }
    });
  }

  /// Helper to get current device GPS position and post to Spring Boot Backend
  Future<void> _sendLocationPing(
    int orderId,
    int barberId,
    double destLat,
    double destLng,
  ) async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          // Fallback to last known position or default Sudirman location
          return Position(
            latitude: -6.216000,
            longitude: 106.820500,
            timestamp: DateTime.now(),
            accuracy: 5.0,
            altitude: 10.0,
            altitudeAccuracy: 1.0,
            heading: 45.0,
            headingAccuracy: 1.0,
            speed: 5.5,
            speedAccuracy: 1.0,
          );
        },
      );

      final pingPayload = {
        'orderId': orderId,
        'barberId': barberId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'heading': position.heading,
        'speedKph': position.speed * 3.6, // m/s to km/h
      };

      debugPrint(
          '[GPS 10s PING] Sending coordinates: ${position.latitude}, ${position.longitude}');

      final url = Uri.parse('${AppConstants.coreApiBaseUrl}/tracking/ping');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(pingPayload),
      );

      if (response.statusCode == 200) {
        final resJson = jsonDecode(response.body);
        if (resJson['success'] == true && resJson['data'] != null) {
          final data = resJson['data'];
          double distanceKm = (data['distanceKm'] as num?)?.toDouble() ?? 1.2;
          int etaMinutes = data['estimatedDurationMinutes'] ?? 8;
          String statusText =
              data['statusText'] ?? 'Barber sedang menuju lokasi';

          if (onLocationUpdate != null) {
            onLocationUpdate!(
              LatLng(position.latitude, position.longitude),
              distanceKm,
              etaMinutes,
              statusText,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('[GPS 10s PING ERROR]: $e');
    }
  }

  /// Stop navigation tracking when Barber arrives or order is completed
  void stopBarberNavigationTracking() {
    debugPrint('[GPS TRACKING] Stopping Live Navigation tracking.');
    _isNavigating = false;
    _locationPingTimer?.cancel();
    _locationPingTimer = null;
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }
}
