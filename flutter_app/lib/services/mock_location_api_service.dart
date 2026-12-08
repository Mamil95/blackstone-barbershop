import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/barber_location_model.dart';
import '../models/booking_order_model.dart';

/// Mock API Service untuk endpoint lokasi dan booking
/// Placeholder sampai backend Spring Boot/PHP hidup
///
/// Endpoint yang disimulasikan:
///   GET  /api/locations         — Daftar titik lokasi + barber staff
///   POST /api/locations         — Barber mendaftarkan titik baru
///   POST /api/booking           — Customer membuat pesanan
///   PATCH /api/staff/:id/status — Barber update status individu
class MockLocationApiService {
  // Singleton
  static final MockLocationApiService _instance = MockLocationApiService._();
  factory MockLocationApiService() => _instance;
  MockLocationApiService._();

  /// In-memory data store (simulates MySQL rows)
  final List<BarberLocation> _locations = List.from(BarberLocation.mockLocations);
  final List<BookingOrder> _orders = [];

  // ──────────────────────────────────────────────────────────
  // GET /api/locations
  // ──────────────────────────────────────────────────────────
  Future<List<BarberLocation>> getLocations() async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 300));
    debugPrint('[MOCK API] GET /api/locations → ${_locations.length} locations');
    return List.unmodifiable(_locations);
  }

  /// Get a single location by id
  Future<BarberLocation?> getLocationById(int id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    try {
      return _locations.firstWhere((loc) => loc.id == id);
    } catch (_) {
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────
  // POST /api/locations
  // ──────────────────────────────────────────────────────────
  Future<BarberLocation> createLocation({
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    required LocationType locationType,
    required int ownerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final newLocation = BarberLocation(
      id: _locations.length + 1,
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      locationType: locationType,
      ownerId: ownerId,
      staff: [], // Owner will add staff separately
    );

    _locations.add(newLocation);
    debugPrint('[MOCK API] POST /api/locations → Created "${newLocation.name}" (id: ${newLocation.id})');
    return newLocation;
  }

  // ──────────────────────────────────────────────────────────
  // PATCH /api/staff/:staffId/status
  // ──────────────────────────────────────────────────────────
  Future<bool> updateBarberStatus({
    required int staffId,
    required BarberAvailability newStatus,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    for (int locIndex = 0; locIndex < _locations.length; locIndex++) {
      final location = _locations[locIndex];
      for (int staffIndex = 0; staffIndex < location.staff.length; staffIndex++) {
        if (location.staff[staffIndex].id == staffId) {
          // Create updated staff (immutable replacement)
          final oldStaff = location.staff[staffIndex];
          final updatedStaff = BarberStaff(
            id: oldStaff.id,
            name: oldStaff.name,
            title: oldStaff.title,
            experienceYears: oldStaff.experienceYears,
            rating: oldStaff.rating,
            totalReviews: oldStaff.totalReviews,
            avatarUrl: oldStaff.avatarUrl,
            availability: newStatus,
            currentServiceInfo: newStatus == BarberAvailability.busy ? 'Haircut in progress' : null,
          );

          // Rebuild staff list
          final updatedStaffList = List<BarberStaff>.from(location.staff);
          updatedStaffList[staffIndex] = updatedStaff;

          // Rebuild location
          _locations[locIndex] = BarberLocation(
            id: location.id,
            name: location.name,
            address: location.address,
            latitude: location.latitude,
            longitude: location.longitude,
            locationType: location.locationType,
            imageUrl: location.imageUrl,
            distanceKm: location.distanceKm,
            ownerId: location.ownerId,
            staff: updatedStaffList,
          );

          debugPrint('[MOCK API] PATCH /api/staff/$staffId/status → ${newStatus.label}');
          return true;
        }
      }
    }
    return false;
  }

  // ──────────────────────────────────────────────────────────
  // POST /api/booking
  // ──────────────────────────────────────────────────────────
  Future<BookingOrder> createBooking(BookingOrder order) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final confirmedOrder = BookingOrder(
      orderCode: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      customerId: order.customerId,
      barberId: order.barberId,
      barberName: order.barberName,
      locationId: order.locationId,
      locationName: order.locationName,
      bookingType: order.bookingType,
      services: order.services,
      serviceSubtotal: order.serviceSubtotal,
      transportFee: order.transportFee,
      platformFee: order.platformFee,
      totalAmount: order.totalAmount,
      paymentMethod: order.paymentMethod,
      status: OrderStatus.confirmed,
      scheduledDate: order.scheduledDate,
      scheduledTime: order.scheduledTime,
      deliveryAddress: order.deliveryAddress,
    );

    _orders.add(confirmedOrder);
    debugPrint('[MOCK API] POST /api/booking → ${confirmedOrder.orderCode} for barber ${confirmedOrder.barberName}');
    return confirmedOrder;
  }

  // ──────────────────────────────────────────────────────────
  // POST /api/locations/:locationId/staff  (Add staff to location)
  // ──────────────────────────────────────────────────────────
  Future<bool> addStaffToLocation({
    required int locationId,
    required BarberStaff newStaff,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    for (int i = 0; i < _locations.length; i++) {
      if (_locations[i].id == locationId) {
        final updatedStaffList = List<BarberStaff>.from(_locations[i].staff)..add(newStaff);
        final loc = _locations[i];
        _locations[i] = BarberLocation(
          id: loc.id,
          name: loc.name,
          address: loc.address,
          latitude: loc.latitude,
          longitude: loc.longitude,
          locationType: loc.locationType,
          imageUrl: loc.imageUrl,
          distanceKm: loc.distanceKm,
          ownerId: loc.ownerId,
          staff: updatedStaffList,
        );
        debugPrint('[MOCK API] POST /api/locations/$locationId/staff → Added "${newStaff.name}"');
        return true;
      }
    }
    return false;
  }
}
