import 'service_model.dart';

/// Jenis layanan booking
enum BookingType {
  inStore,     // Pangkas di Tempat
  homeService, // Home Service
}

extension BookingTypeX on BookingType {
  String get label {
    switch (this) {
      case BookingType.inStore:
        return 'Pangkas di Tempat';
      case BookingType.homeService:
        return 'Home Service';
    }
  }

  String get icon {
    switch (this) {
      case BookingType.inStore:
        return '🪑';
      case BookingType.homeService:
        return '🏠';
    }
  }
}

/// Metode pembayaran
enum PaymentMethod {
  qris,
  bankTransfer,
  ewallet,
  cash,
  cod,
}

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.bankTransfer:
        return 'Transfer Bank (VA)';
      case PaymentMethod.ewallet:
        return 'E-Wallet';
      case PaymentMethod.cash:
        return 'Tunai';
      case PaymentMethod.cod:
        return 'COD';
    }
  }
}

/// Status pesanan
enum OrderStatus {
  pending,
  confirmed,
  barberAssigned,
  onTheWay,
  arrived,
  inProgress,
  completed,
  cancelled,
}

/// Model pesanan booking customer
class BookingOrder {
  final int? backendOrderId;
  final String? orderCode;
  final String? paymentUrl;
  final String paymentStatus;
  final int customerId;
  final int barberId;
  final String barberName;
  final int locationId;
  final String locationName;
  final BookingType bookingType;
  final List<ServiceModel> services;
  final double serviceSubtotal;
  final double transportFee;
  final double platformFee;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final String? scheduledDate;
  final String? scheduledTime;
  final String? deliveryAddress;

  const BookingOrder({
    this.backendOrderId,
    this.orderCode,
    this.paymentUrl,
    this.paymentStatus = 'UNPAID',
    required this.customerId,
    required this.barberId,
    required this.barberName,
    required this.locationId,
    required this.locationName,
    required this.bookingType,
    this.services = const [],
    this.serviceSubtotal = 0,
    this.transportFee = 0,
    this.platformFee = 2000,
    this.totalAmount = 0,
    this.paymentMethod = PaymentMethod.qris,
    this.status = OrderStatus.pending,
    this.scheduledDate,
    this.scheduledTime,
    this.deliveryAddress,
  });

  Map<String, dynamic> toJson() => {
        'orderCode': orderCode,
        'customerId': customerId,
        'barberId': barberId,
        'barberName': barberName,
        'locationId': locationId,
        'locationName': locationName,
        'bookingType': bookingType.name,
        'serviceSubtotal': serviceSubtotal,
        'transportFee': transportFee,
        'platformFee': platformFee,
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod.name,
        'status': status.name,
        'scheduledDate': scheduledDate,
        'scheduledTime': scheduledTime,
        'deliveryAddress': deliveryAddress,
      };

  BookingOrder copyWith({
    String? paymentStatus,
    OrderStatus? status,
  }) {
    return BookingOrder(
      backendOrderId: backendOrderId,
      orderCode: orderCode,
      paymentUrl: paymentUrl,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      customerId: customerId,
      barberId: barberId,
      barberName: barberName,
      locationId: locationId,
      locationName: locationName,
      bookingType: bookingType,
      services: services,
      serviceSubtotal: serviceSubtotal,
      transportFee: transportFee,
      platformFee: platformFee,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      scheduledDate: scheduledDate,
      scheduledTime: scheduledTime,
      deliveryAddress: deliveryAddress,
    );
  }
}
