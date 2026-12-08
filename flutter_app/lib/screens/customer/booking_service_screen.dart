import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import '../../controllers/booking_controller.dart';
import '../../models/barber_model.dart';
import '../../models/barber_location_model.dart';
import '../../models/booking_order_model.dart';
import '../../models/service_model.dart';
import '../../widgets/schedule_calendar_picker.dart';
import 'checkout_screen.dart';

/// Layar pemilihan layanan (In-Store vs Home Service) + checkout pembayaran.
/// Ditampilkan setelah customer memilih barber dari LocationDrawer.
class BookingServiceScreen extends StatefulWidget {
  final BarberLocation location;
  final BarberStaff barber;

  const BookingServiceScreen({
    super.key,
    required this.location,
    required this.barber,
  });

  @override
  State<BookingServiceScreen> createState() => _BookingServiceScreenState();
}

class _BookingServiceScreenState extends State<BookingServiceScreen> {
  BookingType _bookingType = BookingType.inStore;
  PaymentMethod _paymentMethod = PaymentMethod.qris;
  final List<ServiceModel> _selectedServices = [];
  bool _isSubmitting = false;
  late final BookingController _bookingController;
  final TextEditingController _addressTitleController = TextEditingController();
  final TextEditingController _addressDetailsController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _bookingController = Get.isRegistered<BookingController>()
        ? Get.find<BookingController>()
        : Get.put(BookingController());
    _selectedServices.add(ServiceModel.defaultServices[0]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncBookingDraft();
    });
  }

  void _syncBookingDraft() {
    _bookingController.prepareBooking(
      barber: BarberModel(
        id: widget.barber.id,
        name: widget.barber.name,
        title: widget.barber.title,
        experienceYears: widget.barber.experienceYears,
        rating: widget.barber.rating,
        totalReviews: widget.barber.totalReviews,
        totalJobs: 0,
        transportFee: 25000,
        avatarUrl: widget.barber.avatarUrl,
      ),
      services: _selectedServices,
      type: _bookingType,
      addressName: _addressTitleController.text,
      address: _addressDetailsController.text,
    );
  }

  double get _serviceSubtotal =>
      _selectedServices.fold(0, (sum, s) => sum + s.price);

  double get _transportFee =>
      _bookingType == BookingType.homeService ? 25000 : 0;

  double get _platformFee => 2000;

  double get _total => _serviceSubtotal + _transportFee + _platformFee;

  void _toggleService(ServiceModel service) {
    setState(() {
      if (_selectedServices.any((s) => s.id == service.id)) {
        _selectedServices.removeWhere((s) => s.id == service.id);
      } else {
        _selectedServices.add(service);
      }
      _syncBookingDraft();
    });
  }

  Future<void> _confirmBooking() async {
    if (_selectedServices.isEmpty) {
      Get.snackbar(
        'Pilih Layanan',
        'Silakan pilih minimal satu layanan.',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }
    if (_bookingType == BookingType.homeService &&
        (_addressTitleController.text.trim().isEmpty ||
            _addressDetailsController.text.trim().isEmpty)) {
      Get.snackbar(
        'Alamat diperlukan',
        'Masukkan nama dan alamat lengkap untuk layanan home service.',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      _syncBookingDraft();
      await Get.to(() => CheckoutScreen(
            initialPaymentMethod:
                _paymentMethod == PaymentMethod.bankTransfer ? 1 : 0,
          ));
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Checkout tidak dapat dibuka. Silakan coba kembali.',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _addressTitleController.dispose();
    _addressDetailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back, color: BlackstoneTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Pemesanan Layanan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Selected Barber Card ──
            _buildBarberCard(),
            const SizedBox(height: 20),

            // ── Booking Type Selector ──
            _sectionTitle('JENIS LAYANAN'),
            const SizedBox(height: 10),
            _buildBookingTypeSelector(),
            if (_bookingType == BookingType.homeService) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _addressTitleController,
                onChanged: (_) => _syncBookingDraft(),
                decoration: const InputDecoration(
                  labelText: 'Nama alamat',
                  hintText: 'Rumah, apartemen, atau kantor',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _addressDetailsController,
                onChanged: (_) => _syncBookingDraft(),
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat lengkap',
                  hintText: 'Jalan, nomor, area, dan instruksi akses',
                ),
              ),
            ],
            const SizedBox(height: 20),

            _sectionTitle('PILIH JADWAL'),
            const SizedBox(height: 10),
            const ScheduleCalendarPicker(),
            const SizedBox(height: 20),

            // ── Service Selection ──
            _sectionTitle('PILIH LAYANAN'),
            const SizedBox(height: 10),
            ...ServiceModel.defaultServices.map((s) => _buildServiceTile(s)),
            const SizedBox(height: 20),

            // ── Order Summary ──
            _sectionTitle('RINGKASAN PEMBAYARAN'),
            const SizedBox(height: 10),
            _buildOrderSummary(),
            const SizedBox(height: 20),

            // ── Payment Method ──
            _sectionTitle('METODE PEMBAYARAN'),
            const SizedBox(height: 10),
            _buildPaymentMethods(),
            const SizedBox(height: 24),

            // ── Confirm Button ──
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: BlackstoneTheme.primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'KONFIRMASI PEMBAYARAN',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────
  // SECTION TITLE
  // ────────────────────────────────────────────────
  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: BlackstoneTheme.primaryGold,
      ),
    );
  }

  // ────────────────────────────────────────────────
  // SELECTED BARBER CARD
  // ────────────────────────────────────────────────
  Widget _buildBarberCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: BlackstoneTheme.primaryGold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              widget.barber.avatarUrl,
              width: 54,
              height: 54,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 54,
                height: 54,
                color: BlackstoneTheme.surfaceElevated,
                child:
                    const Icon(Icons.person, color: BlackstoneTheme.textMuted),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.barber.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BlackstoneTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.barber.title} • ${widget.barber.experienceYears} tahun',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BlackstoneTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star,
                        color: BlackstoneTheme.primaryGold, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.barber.rating} (${widget.barber.totalReviews} reviews)',
                      style: const TextStyle(
                        fontSize: 11,
                        color: BlackstoneTheme.primaryGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: BlackstoneTheme.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '🟢 Senggang',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: BlackstoneTheme.success,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────
  // BOOKING TYPE SELECTOR (In-Store / Home Service)
  // ────────────────────────────────────────────────
  Widget _buildBookingTypeSelector() {
    return Row(
      children: [
        _buildTypeChip(BookingType.inStore, Icons.chair, 'Pangkas di Tempat'),
        const SizedBox(width: 10),
        _buildTypeChip(
            BookingType.homeService, Icons.home_work_outlined, 'Home Service'),
      ],
    );
  }

  Widget _buildTypeChip(BookingType type, IconData icon, String label) {
    final isActive = _bookingType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _bookingType = type;
          _syncBookingDraft();
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isActive
                ? BlackstoneTheme.primaryGold.withValues(alpha: 0.15)
                : BlackstoneTheme.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? BlackstoneTheme.primaryGold
                  : BlackstoneTheme.borderSubtle,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isActive
                    ? BlackstoneTheme.primaryGold
                    : BlackstoneTheme.textMuted,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isActive
                      ? BlackstoneTheme.primaryGold
                      : BlackstoneTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────
  // SERVICE SELECTION TILES
  // ────────────────────────────────────────────────
  Widget _buildServiceTile(ServiceModel service) {
    final isSelected = _selectedServices.any((s) => s.id == service.id);

    return GestureDetector(
      onTap: () => _toggleService(service),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? BlackstoneTheme.primaryGold
                : BlackstoneTheme.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Checkbox indicator
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected
                    ? BlackstoneTheme.primaryGold
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected
                      ? BlackstoneTheme.primaryGold
                      : BlackstoneTheme.textMuted,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.black, size: 14)
                  : null,
            ),
            const SizedBox(width: 14),
            // Service info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BlackstoneTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    service.subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: service.isAiRecommendation
                          ? BlackstoneTheme.primaryGold
                          : BlackstoneTheme.textSecondary,
                      fontWeight: service.isAiRecommendation
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            // Price
            Text(
              service.isIncluded
                  ? 'Included'
                  : 'Rp ${_formatPrice(service.price)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: service.isIncluded
                    ? BlackstoneTheme.textMuted
                    : BlackstoneTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────
  // ORDER SUMMARY
  // ────────────────────────────────────────────────
  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Column(
        children: [
          _summaryRow(
              'Subtotal Layanan', 'Rp ${_formatPrice(_serviceSubtotal)}'),
          if (_bookingType == BookingType.homeService)
            _summaryRow('Transport Fee', 'Rp ${_formatPrice(_transportFee)}'),
          _summaryRow('Platform Fee', 'Rp ${_formatPrice(_platformFee)}'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: BlackstoneTheme.borderSubtle, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: BlackstoneTheme.textPrimary,
                ),
              ),
              Text(
                'Rp ${_formatPrice(_total)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: BlackstoneTheme.primaryGold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
                fontSize: 12, color: BlackstoneTheme.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: BlackstoneTheme.textPrimary),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
  }

  // ────────────────────────────────────────────────
  // PAYMENT METHOD SELECTOR
  // ────────────────────────────────────────────────
  Widget _buildPaymentMethods() {
    return Column(
      children: [
        _buildPaymentOption(
          method: PaymentMethod.qris,
          icon: Icons.qr_code_2,
          label: 'QRIS / E-Wallet',
          subtitle: 'Pembayaran dilanjutkan melalui halaman Midtrans.',
        ),
        const SizedBox(height: 8),
        _buildPaymentOption(
          method: PaymentMethod.bankTransfer,
          icon: Icons.account_balance,
          label: 'Bank Transfer',
          subtitle: 'BCA, Mandiri, BNI, BRI',
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required IconData icon,
    required String label,
    String? subtitle,
  }) {
    final isActive = _paymentMethod == method;

    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BlackstoneTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? BlackstoneTheme.primaryGold
                : BlackstoneTheme.borderSubtle,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isActive
                      ? BlackstoneTheme.primaryGold
                      : BlackstoneTheme.textMuted,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isActive
                              ? BlackstoneTheme.textPrimary
                              : BlackstoneTheme.textSecondary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 10,
                            color: BlackstoneTheme.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  isActive ? Icons.check_circle : Icons.radio_button_off,
                  color: isActive
                      ? BlackstoneTheme.primaryGold
                      : BlackstoneTheme.textMuted,
                  size: 22,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
