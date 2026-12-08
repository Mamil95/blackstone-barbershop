/// Status ketersediaan individu barber di sebuah lokasi
enum BarberAvailability {
  /// 🟢 Senggang / Available — siap menerima customer
  available,

  /// 🔴 Sedang Pangkas / Busy — sedang melayani
  busy,

  /// ⚫ Libur / Off — tidak bertugas hari ini
  off,
}

/// Ekstensi helper untuk BarberAvailability
extension BarberAvailabilityX on BarberAvailability {
  String get label {
    switch (this) {
      case BarberAvailability.available:
        return 'Senggang';
      case BarberAvailability.busy:
        return 'Sedang Pangkas';
      case BarberAvailability.off:
        return 'Libur';
    }
  }

  String get emoji {
    switch (this) {
      case BarberAvailability.available:
        return '🟢';
      case BarberAvailability.busy:
        return '🔴';
      case BarberAvailability.off:
        return '⚫';
    }
  }

  /// Apakah barber ini bisa dipilih oleh customer?
  bool get isSelectable => this == BarberAvailability.available;
}

/// Staff barber individual yang bertugas di sebuah lokasi/posko
class BarberStaff {
  final int id;
  final String name;
  final String title;
  final int experienceYears;
  final double rating;
  final int totalReviews;
  final String avatarUrl;
  final BarberAvailability availability;
  final String? currentServiceInfo; // e.g. "Haircut — 15 min left"

  const BarberStaff({
    required this.id,
    required this.name,
    required this.title,
    required this.experienceYears,
    required this.rating,
    required this.totalReviews,
    required this.avatarUrl,
    this.availability = BarberAvailability.available,
    this.currentServiceInfo,
  });

  factory BarberStaff.fromJson(Map<String, dynamic> json) {
    return BarberStaff(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      title: json['title'] ?? 'Barber',
      experienceYears: json['experienceYears'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['totalReviews'] ?? 0,
      avatarUrl: json['avatarUrl'] ?? '',
      availability: _parseAvailability(json['availability']),
      currentServiceInfo: json['currentServiceInfo'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'title': title,
        'experienceYears': experienceYears,
        'rating': rating,
        'totalReviews': totalReviews,
        'avatarUrl': avatarUrl,
        'availability': availability.name,
        'currentServiceInfo': currentServiceInfo,
      };

  static BarberAvailability _parseAvailability(String? value) {
    switch (value?.toUpperCase()) {
      case 'AVAILABLE':
        return BarberAvailability.available;
      case 'BUSY':
        return BarberAvailability.busy;
      case 'OFF':
        return BarberAvailability.off;
      default:
        return BarberAvailability.off;
    }
  }

  /// Berapa banyak barber yang available di sebuah list?
  static int countAvailable(List<BarberStaff> staffList) {
    return staffList.where((s) => s.availability == BarberAvailability.available).length;
  }
}

/// Jenis lokasi barbershop
enum LocationType {
  barbershop, // Toko permanen
  posko,      // Titik sementara / pop-up
  homeBase,   // Lokasi rumah barber (untuk home-service)
}

/// Model titik lokasi Barbershop/Posko di peta
/// Setiap lokasi memiliki daftar staff barber yang bertugas
class BarberLocation {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final LocationType locationType;
  final String? imageUrl;
  final double distanceKm; // jarak dari posisi customer
  final int ownerId; // barber yang mendaftarkan titik ini
  final List<BarberStaff> staff;

  const BarberLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.locationType = LocationType.barbershop,
    this.imageUrl,
    this.distanceKm = 0.0,
    this.ownerId = 1,
    this.staff = const [],
  });

  /// Total barber yang sedang available
  int get availableCount => BarberStaff.countAvailable(staff);

  /// Total seluruh barber
  int get totalStaff => staff.length;

  /// Label ringkas "2/4 Senggang"
  String get availabilitySummary => '$availableCount/$totalStaff Senggang';

  /// Apakah setidaknya 1 barber available?
  bool get hasAvailableBarber => availableCount > 0;

  factory BarberLocation.fromJson(Map<String, dynamic> json) {
    return BarberLocation(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      locationType: _parseLocationType(json['locationType']),
      imageUrl: json['imageUrl'],
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      ownerId: json['ownerId'] ?? 1,
      staff: (json['staff'] as List<dynamic>?)
              ?.map((e) => BarberStaff.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'locationType': locationType.name,
        'imageUrl': imageUrl,
        'distanceKm': distanceKm,
        'ownerId': ownerId,
        'staff': staff.map((s) => s.toJson()).toList(),
      };

  static LocationType _parseLocationType(String? value) {
    switch (value?.toUpperCase()) {
      case 'BARBERSHOP':
        return LocationType.barbershop;
      case 'POSKO':
        return LocationType.posko;
      case 'HOMEBASE':
        return LocationType.homeBase;
      default:
        return LocationType.barbershop;
    }
  }

  // ======================================================================
  // MOCK DATA — Titik-titik lokasi barbershop di area Sudirman Jakarta
  // ======================================================================
  static List<BarberLocation> mockLocations = [
    BarberLocation(
      id: 1,
      name: 'Blackstone Central Barbershop',
      address: 'Jl. Jend. Sudirman No. 45, Karet Semanggi, Jakarta Selatan',
      latitude: -6.218500,
      longitude: 106.821000,
      locationType: LocationType.barbershop,
      imageUrl: 'https://images.unsplash.com/photo-1585747860019-8e8e3e8b4e1f?auto=format&fit=crop&w=600&q=80',
      distanceKm: 0.8,
      ownerId: 1,
      staff: [
        BarberStaff(
          id: 1,
          name: 'Marco Veratti',
          title: 'Senior Stylist',
          experienceYears: 8,
          rating: 4.9,
          totalReviews: 450,
          avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.available,
        ),
        BarberStaff(
          id: 2,
          name: 'Andi Pratama',
          title: 'Barber',
          experienceYears: 3,
          rating: 4.7,
          totalReviews: 210,
          avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.busy,
          currentServiceInfo: 'Haircut — 10 min left',
        ),
        BarberStaff(
          id: 3,
          name: 'Suki Hermawan',
          title: 'Junior Barber',
          experienceYears: 1,
          rating: 4.5,
          totalReviews: 85,
          avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.available,
        ),
      ],
    ),
    BarberLocation(
      id: 2,
      name: 'Blackstone Posko Senayan',
      address: 'Jl. Asia Afrika, Senayan, Jakarta Pusat',
      latitude: -6.223800,
      longitude: 106.817500,
      locationType: LocationType.posko,
      imageUrl: 'https://images.unsplash.com/photo-1621605810347-08e42c979ec0?auto=format&fit=crop&w=600&q=80',
      distanceKm: 1.5,
      ownerId: 4,
      staff: [
        BarberStaff(
          id: 4,
          name: 'Andra Wijaya',
          title: 'Master Barber',
          experienceYears: 6,
          rating: 4.8,
          totalReviews: 380,
          avatarUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.available,
        ),
        BarberStaff(
          id: 5,
          name: 'Reza Fahlevi',
          title: 'Barber',
          experienceYears: 2,
          rating: 4.6,
          totalReviews: 120,
          avatarUrl: 'https://images.unsplash.com/photo-1568602471122-7832951cc4c5?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.off,
        ),
      ],
    ),
    BarberLocation(
      id: 3,
      name: 'Blackstone SCBD Corner',
      address: 'Lot 9 SCBD, Jl. Jend. Sudirman Kav. 52-53, Jakarta Selatan',
      latitude: -6.225200,
      longitude: 106.825800,
      locationType: LocationType.barbershop,
      imageUrl: 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=600&q=80',
      distanceKm: 2.1,
      ownerId: 6,
      staff: [
        BarberStaff(
          id: 6,
          name: 'Dimas Arya',
          title: 'Creative Director',
          experienceYears: 10,
          rating: 5.0,
          totalReviews: 820,
          avatarUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.busy,
          currentServiceInfo: 'Full Grooming — 25 min left',
        ),
        BarberStaff(
          id: 7,
          name: 'Fajar Nugroho',
          title: 'Barber',
          experienceYears: 4,
          rating: 4.7,
          totalReviews: 290,
          avatarUrl: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.available,
        ),
        BarberStaff(
          id: 8,
          name: 'Gilang Ramadhan',
          title: 'Junior Barber',
          experienceYears: 1,
          rating: 4.4,
          totalReviews: 60,
          avatarUrl: 'https://images.unsplash.com/photo-1548449112-96a38a643324?auto=format&fit=crop&w=200&q=80',
          availability: BarberAvailability.available,
        ),
      ],
    ),
  ];
}
