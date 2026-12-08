import 'dart:async';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/barber_model.dart';
import '../models/schedule_model.dart';
import '../models/service_model.dart';
import '../models/ai_style_model.dart';
import '../models/booking_order_model.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class BookingController extends GetxController {
  var addressTitle = ''.obs;
  var addressDetails = ''.obs;
  var selectedDayIndex = 0.obs;
  var selectedTimeIndex = 1.obs;
  var selectedBarber = BarberModel.marcoVeratti.obs;
  var selectedServices = <ServiceModel>[].obs;
  var bookingType = BookingType.homeService.obs;
  Rx<AiStyleModel?> selectedAiStyle = Rx<AiStyleModel?>(null);
  Rx<BookingOrder?> activeOrder = Rx<BookingOrder?>(null);
  final RxString orderError = ''.obs;
  var transportFee = 25000.0.obs;
  var platformFee = 2000.0.obs;

  final List<DayScheduleModel> calendarDays = _buildCalendarDays();
  final RxList<TimeSlotModel> timeSlots = <TimeSlotModel>[].obs;

  static String _shortDayName(DateTime date) {
    switch (date.weekday) {
      case DateTime.monday:
        return 'Sen';
      case DateTime.tuesday:
        return 'Sel';
      case DateTime.wednesday:
        return 'Rab';
      case DateTime.thursday:
        return 'Kam';
      case DateTime.friday:
        return 'Jum';
      case DateTime.saturday:
        return 'Sab';
      case DateTime.sunday:
        return 'Min';
      default:
        return 'Sen';
    }
  }

  static String _shortMonthName(DateTime date) {
    switch (date.month) {
      case DateTime.january:
        return 'Jan';
      case DateTime.february:
        return 'Feb';
      case DateTime.march:
        return 'Mar';
      case DateTime.april:
        return 'Apr';
      case DateTime.may:
        return 'Mei';
      case DateTime.june:
        return 'Jun';
      case DateTime.july:
        return 'Jul';
      case DateTime.august:
        return 'Agu';
      case DateTime.september:
        return 'Sep';
      case DateTime.october:
        return 'Okt';
      case DateTime.november:
        return 'Nov';
      case DateTime.december:
        return 'Des';
      default:
        return DateFormat('MMM').format(date);
    }
  }

  static List<DayScheduleModel> _buildCalendarDays() {
    final today = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(today.year, today.month, today.day + index);
      return DayScheduleModel(
        dayName: index == 0 ? 'Hari ini' : _shortDayName(day),
        dateNumber: DateFormat('dd').format(day),
        month: _shortMonthName(day),
        dateTime: day,
        isToday: index == 0,
      );
    });
  }

  @override
  void onInit() {
    super.onInit();
    selectedServices.add(
      ServiceModel(
        id: 1,
        name: 'Gentleman Cut',
        subtitle: '45 Minutes Service',
        price: 150000,
      ),
    );
    unawaited(fetchBarberSlots(calendarDays.first.dateTime));
  }

  void selectDay(int index) {
    selectedDayIndex.value = index;
    selectedTimeIndex.value = 0;
    fetchBarberSlots(calendarDays[index].dateTime);
  }

  /// Ringkasan jadwal terpilih, contoh: "Sab, 12 Okt 2026 • 10:30"
  String get selectedScheduleLabel {
    final day = _safeSelectedDay();
    if (day == null) return 'Pilih tanggal';
    final weekday = _shortDayName(day.dateTime);
    final label = '$weekday, ${day.dateNumber} ${day.month} ${day.dateTime.year}';
    final time = selectedTimeLabel;
    return time.isEmpty ? label : '$label • $time';
  }

  /// Tag singkat untuk hari terpilih, contoh: "HARI INI" atau "OKT".
  String get selectedDayTag {
    final day = _safeSelectedDay();
    if (day == null) return '';
    return day.isToday ? 'HARI INI' : day.month.toUpperCase();
  }

  String get selectedTimeLabel {
    if (timeSlots.isEmpty) return '';
    final index = selectedTimeIndex.value;
    if (index < 0 || index >= timeSlots.length) {
      return '';
    }
    return timeSlots[index].time;
  }

  DayScheduleModel? _safeSelectedDay() {
    if (calendarDays.isEmpty) return null;
    final index = selectedDayIndex.value;
    if (index < 0 || index >= calendarDays.length) return calendarDays.first;
    return calendarDays[index];
  }

  void selectTime(int index) {
    selectedTimeIndex.value = index;
  }

  void prepareBooking({
    required BarberModel barber,
    required List<ServiceModel> services,
    required BookingType type,
    String addressName = '',
    String address = '',
  }) {
    final barberChanged = selectedBarber.value.id != barber.id;
    selectedBarber.value = barber;
    selectedServices.assignAll(services);
    bookingType.value = type;
    addressTitle.value = addressName;
    addressDetails.value = address;
    transportFee.value = type == BookingType.homeService ? barber.transportFee : 0;
    activeOrder.value = null;
    if (barberChanged) {
      unawaited(fetchBarberSlots(calendarDays[selectedDayIndex.value].dateTime));
    }
  }

  double get serviceSubtotal => selectedServices.fold(0, (sum, item) => sum + item.price);
  double get totalPayment => serviceSubtotal + transportFee.value;
  double get checkoutGrandTotal => serviceSubtotal + transportFee.value + platformFee.value;

  String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(amount).replaceAll(',', '.');
  }

  Future<void> fetchBarberSlots(DateTime date) async {
    final response = await ApiService.getBarberSchedule(
      selectedBarber.value.id,
      DateFormat('yyyy-MM-dd').format(date),
    );
    final data = response?['data'];
    final availableSlots = data is Map<String, dynamic> ? data['availableSlots'] : null;
    if (availableSlots is! List) {
      timeSlots.clear();
      return;
    }
    timeSlots.assignAll(availableSlots.whereType<Map<String, dynamic>>().map((slot) {
      final startTime = slot['startTime']?.toString() ?? '';
      return TimeSlotModel(
        id: (slot['slotId'] as num?)?.toInt() ?? 0,
        time: startTime.length >= 5 ? startTime.substring(0, 5) : startTime,
        isAvailable: slot['status'] == 'AVAILABLE',
      );
    }).where((slot) => slot.isAvailable));
    if (selectedTimeIndex.value >= timeSlots.length) {
      selectedTimeIndex.value = 0;
    }
  }

  Future<bool> submitOrder(String paymentMethod) async {
    orderError.value = '';
    if (activeOrder.value != null) {
      return true;
    }
    final homeService = bookingType.value == BookingType.homeService;
    if (selectedServices.isEmpty ||
        (homeService && (addressTitle.value.trim().isEmpty || addressDetails.value.trim().isEmpty))) {
      orderError.value = 'Pilih layanan dan lengkapi alamat home service.';
      return false;
    }
    final date = calendarDays[selectedDayIndex.value].dateTime;
    await fetchBarberSlots(date);
    if (timeSlots.isEmpty || selectedTimeIndex.value >= timeSlots.length) {
      orderError.value = 'Tidak ada jadwal tersedia pada tanggal tersebut. Pilih jadwal lain.';
      return false;
    }
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    final time = timeSlots[selectedTimeIndex.value].time;
    final payOnDelivery =
        paymentMethod.toUpperCase() == 'CASH' || paymentMethod.toUpperCase() == 'COD';
    late final Map<String, dynamic>? result;
    try {
      result = await ApiService.createOrder(
        barberId: selectedBarber.value.id,
        serviceType: homeService ? 'HOME_SERVICE' : 'IN_STORE',
        bookingDate: dateStr,
        bookingTime: '$time:00',
        deliveryAddressTitle: addressTitle.value.trim(),
        deliveryAddressDetails: addressDetails.value.trim(),
        serviceIds: selectedServices.map((service) => service.id).toList(),
        aiShape: selectedAiStyle.value == null ? null : 'Oval',
        aiStyle: selectedAiStyle.value?.name,
        aiMatch: selectedAiStyle.value?.matchPercentage,
        paymentMethod: paymentMethod,
      );
    } catch (error) {
      orderError.value = error.toString().replaceFirst('Exception: ', '');
      return false;
    }
    if (result == null || result['orderId'] is! num) {
      orderError.value = 'Server tidak mengembalikan data pesanan yang valid.';
      return false;
    }

    final orderId = (result['orderId'] as num).toInt();
    final roleId = int.tryParse(Get.find<AuthController>().userId.value) ?? 0;
    final paymentStatus = result['paymentStatus'] as String? ?? 'UNPAID';
    activeOrder.value = BookingOrder(
      backendOrderId: orderId,
      orderCode: result['orderCode'] as String?,
      paymentUrl: result['paymentUrl'] as String?,
      paymentStatus: paymentStatus,
      customerId: roleId,
      barberId: selectedBarber.value.id,
      barberName: result['barberName'] as String? ?? selectedBarber.value.name,
      locationId: 1,
      locationName: addressTitle.value,
      bookingType: result['serviceType'] == 'IN_STORE' ? BookingType.inStore : BookingType.homeService,
      services: selectedServices.toList(),
      serviceSubtotal: (result['serviceSubtotal'] as num?)?.toDouble() ?? serviceSubtotal,
      transportFee: (result['transportFee'] as num?)?.toDouble() ?? transportFee.value,
      platformFee: (result['platformFee'] as num?)?.toDouble() ?? platformFee.value,
      totalAmount: (result['totalAmount'] as num?)?.toDouble() ?? checkoutGrandTotal,
      paymentMethod: switch (paymentMethod.toUpperCase()) {
        'BANK_TRANSFER_VA' || 'BANK_TRANSFER' => PaymentMethod.bankTransfer,
        'EWALLET' || 'E_WALLET' || 'GOPAY' => PaymentMethod.ewallet,
        'CASH' => PaymentMethod.cash,
        'COD' => PaymentMethod.cod,
        'QRIS' => PaymentMethod.qris,
        _ => PaymentMethod.qris,
      },
      status: _parseOrderStatus(result['orderStatus'] as String?) ??
          (paymentStatus == 'PAID' || payOnDelivery
              ? OrderStatus.barberAssigned
              : OrderStatus.pending),
      scheduledDate: dateStr,
      scheduledTime: time,
      deliveryAddress: homeService ? '${addressTitle.value}, ${addressDetails.value}' : null,
    );
    return true;
  }

  Future<bool> refreshPaymentStatus() async {
    final order = activeOrder.value;
    if (order?.backendOrderId == null) return false;
    final response = await ApiService.getOrder(order!.backendOrderId!);
    if (response == null) return false;
    final paymentStatus = response['paymentStatus'] as String? ?? order.paymentStatus;
    activeOrder.value = order.copyWith(
      paymentStatus: paymentStatus,
      status: _parseOrderStatus(response['orderStatus'] as String?) ??
          (paymentStatus == 'PAID' ? OrderStatus.barberAssigned : order.status),
    );
    return paymentStatus == 'PAID';
  }

  OrderStatus? _parseOrderStatus(String? status) {
    return switch (status) {
      'PENDING_PAYMENT' => OrderStatus.pending,
      'BARBER_ASSIGNED' => OrderStatus.barberAssigned,
      'ON_THE_WAY' => OrderStatus.onTheWay,
      'ARRIVED' => OrderStatus.arrived,
      'IN_PROGRESS' => OrderStatus.inProgress,
      'COMPLETED' => OrderStatus.completed,
      'CANCELLED' => OrderStatus.cancelled,
      _ => null,
    };
  }
}
