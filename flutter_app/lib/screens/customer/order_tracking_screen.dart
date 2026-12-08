import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../config/theme.dart';
import '../../controllers/booking_controller.dart';
import '../../config/map_styles.dart';
import '../../models/booking_order_model.dart';
import '../../widgets/demo_map_fallback.dart';

/// Screen untuk melacak pesanan aktif (Customer side) secara real-time.
/// Menampilkan status linimasa, lokasi barber/posko pada peta, detail invoice, dan tombol aksi.
class OrderTrackingScreen extends StatefulWidget {
  final BookingOrder order;

  const OrderTrackingScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late OrderStatus _currentStatus;
  Timer? _cashPaymentRefreshTimer;
  bool _isRefreshingCashPayment = false;

  // Posisi simulasi Barber & Customer
  late LatLng _barberPos;
  late LatLng _customerPos;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
    _initPositions();
    if (widget.order.paymentMethod == PaymentMethod.cash &&
        widget.order.backendOrderId != null) {
      _cashPaymentRefreshTimer = Timer.periodic(
        const Duration(seconds: 8),
        (_) => unawaited(_refreshCashPaymentStatus()),
      );
      unawaited(_refreshCashPaymentStatus());
    }
  }

  @override
  void dispose() {
    _cashPaymentRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshCashPaymentStatus() async {
    if (_isRefreshingCashPayment || !Get.isRegistered<BookingController>()) {
      return;
    }
    _isRefreshingCashPayment = true;
    try {
      final booking = Get.find<BookingController>();
      final paid = await booking.refreshPaymentStatus();
      final latestOrder = booking.activeOrder.value;
      if (paid && latestOrder != null && mounted) {
        setState(() => _currentStatus = latestOrder.status);
      }
    } catch (error) {
      debugPrint('[ORDER TRACKING] Cash payment refresh failed: $error');
    } finally {
      _isRefreshingCashPayment = false;
    }
  }

  void _initPositions() {
    // Default lokasi posko/barber
    _barberPos = const LatLng(-6.2088, 106.8456);

    // Default lokasi customer (misal offset sedikit jika home service)
    if (widget.order.bookingType == BookingType.homeService) {
      _customerPos = LatLng(
        _barberPos.latitude + 0.008,
        _barberPos.longitude + 0.006,
      );
    } else {
      _customerPos = _barberPos;
    }

    _updateMarkers();
  }

  void _updateMarkers() {
    final markers = <Marker>{};

    // Marker Posko / Barber
    markers.add(
      Marker(
        markerId: const MarkerId('barber_pos'),
        position: _barberPos,
        infoWindow: InfoWindow(
          title: widget.order.barberName,
          snippet: widget.order.bookingType == BookingType.homeService
              ? 'Posisi Barber'
              : 'Lokasi Barbershop',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
      ),
    );

    // Marker Customer (jika home service)
    if (widget.order.bookingType == BookingType.homeService) {
      markers.add(
        Marker(
          markerId: const MarkerId('customer_pos'),
          position: _customerPos,
          infoWindow: const InfoWindow(
            title: 'Lokasi Anda',
            snippet: 'Tujuan Home Service',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );

      // Garis rute simulasi
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_barberPos, _customerPos],
          color: BlackstoneTheme.primaryGold,
          width: 4,
          patterns: [PatternItem.dash(10), PatternItem.gap(5)],
        ),
      };
    }

    setState(() {
      _markers = markers;
    });
  }

  @override
  Widget build(BuildContext context) {
    final codeDisplay = widget.order.orderCode ?? 'ORD-1001';

    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: BlackstoneTheme.textPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lacak Pesanan #$codeDisplay',
              style: const TextStyle(
                  color: BlackstoneTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            Text(
              widget.order.bookingType == BookingType.homeService
                  ? 'Home Service'
                  : 'Pangkas di Tempat',
              style: const TextStyle(
                  color: BlackstoneTheme.primaryGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded,
                color: BlackstoneTheme.textSecondary),
            onPressed: () {
              Get.snackbar(
                'Bantuan',
                'Hubungi CS Blackstone jika mengalami kendala dengan pesanan Anda.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: BlackstoneTheme.surfaceCard,
                colorText: BlackstoneTheme.textPrimary,
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Google Map Tracking
          if (kIsWeb)
            DemoMapFallback(
              title: widget.order.barberName,
              subtitle: widget.order.bookingType == BookingType.homeService
                  ? 'Rute home service simulasi'
                  : 'Lokasi barbershop simulasi',
            )
          else
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _barberPos,
                zoom: 14.5,
              ),
              style: MapStyles.darkMapStyle,
              markers: _markers,
              polylines: _polylines,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),

          // 2. Draggable/Bottom Sheet Tracking Details
          DraggableScrollableSheet(
            initialChildSize: 0.52,
            minChildSize: 0.25,
            maxChildSize: 0.88,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: BlackstoneTheme.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 20,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Handle Bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: BlackstoneTheme.borderSubtle,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Header Card
                    _buildStatusHeaderCard(),

                    if (widget.order.paymentMethod == PaymentMethod.cash) ...[
                      const SizedBox(height: 12),
                      _buildCashPaymentStatusCard(),
                    ],

                    const SizedBox(height: 20),

                    // Barber Info & Direct Call/Chat
                    _buildBarberProfileCard(),

                    const SizedBox(height: 20),

                    // Progress Timeline
                    _buildProgressTimeline(),

                    const SizedBox(height: 20),

                    // Invoice & Service Summary
                    _buildOrderSummary(),

                    const SizedBox(height: 20),

                    // Cancel Order Button (If pending)
                    if (_currentStatus == OrderStatus.pending ||
                        _currentStatus == OrderStatus.confirmed)
                      OutlinedButton(
                        onPressed: _showCancelDialog,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: BlackstoneTheme.error),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Batalkan Pesanan',
                          style: TextStyle(
                              color: BlackstoneTheme.error,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHeaderCard() {
    String statusTitle;
    String statusSubtitle;
    IconData statusIcon;
    Color statusColor;

    switch (_currentStatus) {
      case OrderStatus.pending:
        statusTitle = 'Menunggu Konfirmasi';
        statusSubtitle = 'Barber sedang meninjau pesanan Anda...';
        statusIcon = Icons.hourglass_top_rounded;
        statusColor = Colors.orangeAccent;
        break;
      case OrderStatus.barberAssigned:
      case OrderStatus.confirmed:
        statusTitle = 'Pesanan Diterima!';
        statusSubtitle = widget.order.bookingType == BookingType.homeService
            ? 'Barber bersiap menuju lokasi Anda.'
            : 'Silakan datang ke barbershop sesuai jadwal.';
        statusIcon = Icons.check_circle_outline_rounded;
        statusColor = BlackstoneTheme.primaryGold;
        break;
      case OrderStatus.onTheWay:
        statusTitle = 'Barber Dalam Perjalanan';
        statusSubtitle = 'Estimasi tiba dalam 15 - 20 menit.';
        statusIcon = Icons.two_wheeler_rounded;
        statusColor = Colors.lightBlueAccent;
        break;
      case OrderStatus.arrived:
        statusTitle = 'Barber Sudah Tiba';
        statusSubtitle = 'Barber sudah tiba di lokasi layanan.';
        statusIcon = Icons.location_on_outlined;
        statusColor = BlackstoneTheme.primaryGold;
        break;
      case OrderStatus.inProgress:
        statusTitle = 'Sedang Berlangsung';
        statusSubtitle =
            'Proses pemangkasan sedang berjalan. Nikmati layanannya!';
        statusIcon = Icons.content_cut_rounded;
        statusColor = BlackstoneTheme.success;
        break;
      case OrderStatus.completed:
        statusTitle = 'Layanan Selesai';
        statusSubtitle =
            'Terima kasih telah menggunakan Blackstone Barbershop.';
        statusIcon = Icons.verified_rounded;
        statusColor = BlackstoneTheme.success;
        break;
      case OrderStatus.cancelled:
        statusTitle = 'Pesanan Dibatalkan';
        statusSubtitle = 'Pesanan ini telah dibatalkan.';
        statusIcon = Icons.cancel_outlined;
        statusColor = BlackstoneTheme.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusTitle,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusSubtitle,
                  style: const TextStyle(
                      color: BlackstoneTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCashPaymentStatusCard() {
    final booking = Get.find<BookingController>();
    return Obx(() {
      final order = booking.activeOrder.value ?? widget.order;
      final paid = order.paymentStatus == 'PAID';
      final color =
          paid ? BlackstoneTheme.success : BlackstoneTheme.primaryGold;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(
              paid ? Icons.check_circle_outline : Icons.payments_outlined,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                paid
                    ? 'Pembayaran tunai sudah dikonfirmasi barber.'
                    : 'Bayar langsung kepada barber. Menunggu barber mengonfirmasi pembayaran.',
                style: const TextStyle(
                  color: BlackstoneTheme.textPrimary,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
            if (_isRefreshingCashPayment)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: BlackstoneTheme.primaryGold,
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildBarberProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: BlackstoneTheme.borderSubtle,
            child: Icon(Icons.person,
                color: BlackstoneTheme.textSecondary, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.order.barberName,
                  style: const TextStyle(
                    color: BlackstoneTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: BlackstoneTheme.primaryGold, size: 16),
                    const SizedBox(width: 4),
                    const Text(
                      '4.9',
                      style: TextStyle(
                          color: BlackstoneTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${widget.order.locationName}',
                      style: const TextStyle(
                          color: BlackstoneTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Action buttons: Chat & Call
          Row(
            children: [
              _buildCircleActionButton(
                icon: Icons.chat_bubble_outline_rounded,
                color: BlackstoneTheme.primaryGold,
                onTap: () {
                  Get.snackbar(
                    'Chat Barber',
                    'Fitur pesan instan dengan ${widget.order.barberName}',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: BlackstoneTheme.surfaceCard,
                    colorText: BlackstoneTheme.textPrimary,
                  );
                },
              ),
              const SizedBox(width: 8),
              _buildCircleActionButton(
                icon: Icons.phone_outlined,
                color: BlackstoneTheme.success,
                onTap: () {
                  Get.snackbar(
                    'Telepon',
                    'Menghubungi ${widget.order.barberName}...',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: BlackstoneTheme.surfaceCard,
                    colorText: BlackstoneTheme.textPrimary,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircleActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Widget _buildProgressTimeline() {
    final steps = [
      {'status': OrderStatus.pending, 'label': 'Dipesan'},
      {'status': OrderStatus.confirmed, 'label': 'Dikonfirmasi'},
      if (widget.order.bookingType == BookingType.homeService)
        {'status': OrderStatus.onTheWay, 'label': 'Menuju Lokasi'},
      {'status': OrderStatus.inProgress, 'label': 'Proses Pangkas'},
      {'status': OrderStatus.completed, 'label': 'Selesai'},
    ];

    int currentStepIndex =
        steps.indexWhere((s) => s['status'] == _currentStatus);
    if (currentStepIndex == -1) currentStepIndex = 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Pesanan',
            style: TextStyle(
                color: BlackstoneTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(steps.length, (index) {
              final isDone = index <= currentStepIndex;
              final isCurrent = index == currentStepIndex;

              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (index > 0)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: isDone
                                  ? BlackstoneTheme.primaryGold
                                  : BlackstoneTheme.borderSubtle,
                            ),
                          ),
                        Container(
                          width: isCurrent ? 20 : 14,
                          height: isCurrent ? 20 : 14,
                          decoration: BoxDecoration(
                            color: isDone
                                ? BlackstoneTheme.primaryGold
                                : BlackstoneTheme.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDone
                                  ? BlackstoneTheme.primaryGold
                                  : BlackstoneTheme.borderSubtle,
                              width: 2,
                            ),
                            boxShadow: isCurrent
                                ? [
                                    BoxShadow(
                                      color: BlackstoneTheme.primaryGold
                                          .withValues(alpha: 0.5),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    )
                                  ]
                                : null,
                          ),
                          child: isDone
                              ? const Icon(Icons.check,
                                  size: 10, color: BlackstoneTheme.background)
                              : null,
                        ),
                        if (index < steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: index < currentStepIndex
                                  ? BlackstoneTheme.primaryGold
                                  : BlackstoneTheme.borderSubtle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      steps[index]['label'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDone
                            ? BlackstoneTheme.textPrimary
                            : BlackstoneTheme.textSecondary,
                        fontSize: 10,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Layanan',
            style: TextStyle(
                color: BlackstoneTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...widget.order.services.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.name,
                      style: const TextStyle(
                          color: BlackstoneTheme.textSecondary, fontSize: 13)),
                  Text(
                    'Rp ${s.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: BlackstoneTheme.borderSubtle, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Metode Pembayaran',
                  style: TextStyle(
                      color: BlackstoneTheme.textSecondary, fontSize: 13)),
              Text(
                widget.order.paymentMethod.label,
                style: const TextStyle(
                    color: BlackstoneTheme.primaryGold,
                    fontSize: 13,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Pembayaran',
                  style: TextStyle(
                      color: BlackstoneTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Text(
                'Rp ${widget.order.totalAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                    color: BlackstoneTheme.primaryGold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: BlackstoneTheme.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Batalkan Pesanan?',
            style: TextStyle(
                color: BlackstoneTheme.textPrimary,
                fontWeight: FontWeight.bold)),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan pesanan ini?',
          style: TextStyle(color: BlackstoneTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Kembali',
                style: TextStyle(color: BlackstoneTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentStatus = OrderStatus.cancelled;
              });
              Get.back();
              Get.snackbar(
                'Pesanan Dibatalkan',
                'Pesanan Anda telah berhasil dibatalkan.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: BlackstoneTheme.error,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: BlackstoneTheme.error),
            child: const Text('Ya, Batalkan',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
