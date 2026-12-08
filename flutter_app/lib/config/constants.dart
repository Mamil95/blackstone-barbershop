
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  static const bool _isRelease = bool.fromEnvironment('dart.vm.product');
  static const String appName = 'Blackstone Barbershop';
  static const String appTagline = 'D2C On-Demand Grooming';
  static const String coreApiBaseUrl = String.fromEnvironment(
    'CORE_API_BASE_URL',
    defaultValue: _isRelease
        ? ''
        : kIsWeb
            ? 'http://localhost:8080/api'
            : 'http://10.0.2.2:8080/api',
  );
  static const String aiApiBaseUrl = String.fromEnvironment(
    'AI_API_BASE_URL',
    defaultValue: _isRelease
        ? ''
        : kIsWeb
            ? 'http://localhost:5000'
            : 'http://10.0.2.2:5000',
  );

  // Default Coordinates (Sudirman, Central Jakarta)
  static const double defaultLat = -6.220500;
  static const double defaultLng = 106.822000;

  // Barber Location Ping Interval in seconds
  static const int locationPingIntervalSeconds = 10;
}