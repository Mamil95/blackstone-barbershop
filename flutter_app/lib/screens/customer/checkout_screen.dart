import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/theme.dart';
import '../../controllers/booking_controller.dart';
import '../../models/booking_order_model.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final int initialPaymentMethod;

  const CheckoutScreen({super.key, this.initialPaymentMethod = 0});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late int _selectedPaymentMethod;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _selectedPaymentMethod = widget.initialPaymentMethod.clamp(0, 4);
  }

  Future<void> _startPayment() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final booking = Get.find<BookingController>();
      var order = booking.activeOrder.value;
      if (order == null) {
        final method = switch (_selectedPaymentMethod) {
          1 => 'BANK_TRANSFER_VA',
          2 => 'EWALLET',
          3 => 'CASH',
          4 => 'COD',
          _ => 'QRIS',
        };
        if (!await booking.submitOrder(method)) {
          _showMessage('Pesanan gagal dibuat',
              booking.orderError.value.isEmpty
                  ? 'Periksa jadwal, layanan, alamat, dan koneksi ke server.'
                  : booking.orderError.value);
          return;
        }
        order = booking.activeOrder.value;
      }

      if (order == null) {
        _showMessage(
            'Pesanan belum tersedia', 'Silakan ulangi proses checkout.');
        return;
      }
      if (order.paymentStatus == 'PAID') {
        _openTracking(order);
        return;
      }
      if (order.paymentMethod == PaymentMethod.cash) {
        _openTracking(order);
        return;
      }

      final paymentUri = Uri.tryParse(order.paymentUrl ?? '');
      if (paymentUri == null ||
          paymentUri.scheme != 'https' ||
          !(paymentUri.host == 'app.midtrans.com' ||
              paymentUri.host == 'app.sandbox.midtrans.com')) {
        _showMessage('Checkout Midtrans tidak tersedia',
            'Silakan hubungi admin untuk memeriksa konfigurasi pembayaran.');
        return;
      }
      if (!await launchUrl(paymentUri, mode: LaunchMode.externalApplication)) {
        _showMessage('Halaman pembayaran gagal dibuka',
            'Periksa browser pada perangkat Anda lalu coba lagi.');
        return;
      }

      if (!mounted) return;
      setState(() {});
      _showMessage(
        'Menunggu pembayaran',
        'Pembayaran hanya dikonfirmasi setelah Midtrans mengirim verifikasi ke server.',
      );
    } catch (error) {
      debugPrint('[CHECKOUT] Payment handoff failed: $error');
      _showMessage('Pembayaran belum dapat dilanjutkan',
          'Silakan coba kembali atau hubungi admin.');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _checkPaymentStatus() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final booking = Get.find<BookingController>();
      final paid = await booking.refreshPaymentStatus();
      final order = booking.activeOrder.value;
      if (paid && order != null) {
        _openTracking(order);
      } else if (order?.paymentMethod == PaymentMethod.cash) {
        _showMessage('Menunggu konfirmasi barber',
            'Bayar langsung kepada barber. Status akan berubah setelah barber mengonfirmasi penerimaan uang.');
      } else {
        _showMessage('Pembayaran belum terverifikasi',
            'Setelah pembayaran selesai, tunggu sebentar lalu cek kembali.');
      }
    } catch (error) {
      debugPrint('[CHECKOUT] Payment status check failed: $error');
      _showMessage('Status pembayaran tidak dapat dimuat',
          'Periksa koneksi lalu coba lagi.');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _openTracking(BookingOrder order) {
    if (!mounted) return;
    Get.off(() => OrderTrackingScreen(order: order));
  }

  void _showMessage(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: BlackstoneTheme.surfaceElevated,
      colorText: BlackstoneTheme.textPrimary,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = Get.find<BookingController>();
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.background,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back, color: BlackstoneTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: BlackstoneTheme.textPrimary),
        ),
      ),
      body: Obx(() {
        final order = booking.activeOrder.value;
        final serviceNames =
            booking.selectedServices.map((service) => service.name).join(', ');
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _sectionTitle('RINGKASAN PESANAN'),
            const SizedBox(height: 12),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    serviceNames.isEmpty
                        ? 'Belum ada layanan dipilih'
                        : serviceNames,
                    style: const TextStyle(
                        color: BlackstoneTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${booking.bookingType.value.label} • ${booking.selectedBarber.value.name}',
                    style: const TextStyle(
                        color: BlackstoneTheme.textSecondary, fontSize: 12),
                  ),
                  if (order?.orderCode != null) ...[
                    const SizedBox(height: 8),
                    Text('Kode: ${order!.orderCode}',
                        style: const TextStyle(
                            color: BlackstoneTheme.textSecondary)),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: BlackstoneTheme.borderSubtle),
                  ),
                  _costRow('Layanan',
                      booking.formatCurrency(booking.serviceSubtotal)),
                  const SizedBox(height: 8),
                  _costRow('Transport',
                      booking.formatCurrency(booking.transportFee.value)),
                  const SizedBox(height: 8),
                  _costRow('Biaya platform',
                      booking.formatCurrency(booking.platformFee.value)),
                  const SizedBox(height: 12),
                  _costRow(
                    'Total',
                    booking.formatCurrency(
                        order?.totalAmount ?? booking.checkoutGrandTotal),
                    emphasized: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionTitle('METODE PEMBAYARAN'),
            const SizedBox(height: 12),
            _paymentOption(0, 'QRIS', 'Scan QRIS melalui Midtrans'),
            const SizedBox(height: 10),
            _paymentOption(1, 'Transfer Bank (VA)',
                'Virtual Account BCA/BNI/BRI/Mandiri'),
            const SizedBox(height: 10),
            _paymentOption(2, 'E-Wallet',
                'GoPay, OVO, DANA, ShopeePay'),
            const SizedBox(height: 10),
            _paymentOption(3, 'Tunai (Cash)', 'Bayar langsung ke barber'),
            const SizedBox(height: 10),
            _paymentOption(4, 'COD', 'Buat pesanan tanpa pembayaran online'),
            const SizedBox(height: 18),
            _card(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.verified_user_outlined,
                      color: BlackstoneTheme.primaryGold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      order == null
                          ? (_selectedPaymentMethod == 3 || _selectedPaymentMethod == 4)
                              ? 'Pesanan dibuat tanpa pembayaran online. Bayar langsung kepada barber setelah layanan.'
                              : 'Pembayaran diproses oleh Midtrans (QRIS / VA / E-Wallet).'
                          : order.paymentMethod == PaymentMethod.cash
                              ? order.paymentStatus == 'PAID'
                                  ? 'Pembayaran tunai sudah dikonfirmasi oleh barber.'
                                  : 'Status: menunggu barber mengonfirmasi uang tunai yang Anda bayarkan.'
                              : 'Status pembayaran: ${order.paymentStatus}. Status berubah setelah pembayaran diverifikasi server.',
                      style: const TextStyle(
                          color: BlackstoneTheme.textSecondary, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _startPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: BlackstoneTheme.primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text(
                        order == null
                            ? (_selectedPaymentMethod == 3 || _selectedPaymentMethod == 4)
                                ? 'BUAT PESANAN'
                                : 'BUAT PESANAN & BAYAR'
                            : order.paymentMethod == PaymentMethod.cash
                                ? 'LIHAT STATUS PESANAN'
                                : 'LANJUTKAN PEMBAYARAN',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            if (order != null && order.paymentStatus != 'PAID') ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isProcessing ? null : _checkPaymentStatus,
                child: Text(order.paymentMethod == PaymentMethod.cash
                    ? 'Perbarui status pembayaran'
                    : 'Saya sudah membayar — cek status'),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _paymentOption(int value, String title, String subtitle) {
    final booking = Get.find<BookingController>();
    final hasOrder = booking.activeOrder.value != null;
    final selected = _selectedPaymentMethod == value;
    return _card(
      child: Material(
        color: Colors.transparent,
        child: RadioGroup<int>(
          groupValue: _selectedPaymentMethod,
          onChanged: (newValue) {
            if (hasOrder || newValue == null) return;
            setState(() => _selectedPaymentMethod = newValue);
          },
          child: RadioListTile<int>(
            value: value,
            activeColor: BlackstoneTheme.primaryGold,
            contentPadding: EdgeInsets.zero,
            title: Text(title,
                style: const TextStyle(
                    color: BlackstoneTheme.textPrimary,
                    fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle,
                style: const TextStyle(
                    color: BlackstoneTheme.textSecondary, fontSize: 12)),
            selected: selected,
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w700,
        color: BlackstoneTheme.textSecondary,
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: child,
    );
  }

  Widget _costRow(String title, String value, {bool emphasized = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: emphasized
                ? BlackstoneTheme.textPrimary
                : BlackstoneTheme.textSecondary,
            fontSize: emphasized ? 15 : 13,
            fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: emphasized
                ? BlackstoneTheme.primaryGold
                : BlackstoneTheme.textPrimary,
            fontSize: emphasized ? 15 : 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
