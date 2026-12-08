class BarberOrder {
  final int id;
  final String orderCode;
  final String customerName;
  final String serviceType;
  final String bookingDate;
  final String bookingTime;
  final String address;
  final String orderStatus;
  final String paymentMethod;
  final String paymentStatus;
  final double totalAmount;
  final List<String> services;

  const BarberOrder({
    required this.id,
    required this.orderCode,
    required this.customerName,
    required this.serviceType,
    required this.bookingDate,
    required this.bookingTime,
    required this.address,
    required this.orderStatus,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.totalAmount,
    required this.services,
  });

  factory BarberOrder.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return BarberOrder(
      id: (json['orderId'] as num?)?.toInt() ?? 0,
      orderCode: json['orderCode']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? 'Pelanggan',
      serviceType: json['serviceType']?.toString() ?? '',
      bookingDate: json['bookingDate']?.toString() ?? '',
      bookingTime: json['bookingTime']?.toString() ?? '',
      address: [
        json['deliveryAddressTitle']?.toString(),
        json['deliveryAddressDetails']?.toString(),
      ].where((part) => part != null && part.isNotEmpty).join(', '),
      orderStatus: json['orderStatus']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      services: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map((item) => item['serviceName']?.toString() ?? '')
              .where((name) => name.isNotEmpty)
              .toList()
          : const [],
    );
  }

  bool get needsCashConfirmation =>
      paymentMethod == 'CASH' && paymentStatus == 'UNPAID';
}
