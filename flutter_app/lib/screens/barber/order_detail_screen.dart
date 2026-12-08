import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../config/theme.dart';
import 'barber_navigation_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BlackstoneTheme.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Detail Pesanan - Home Service',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Customer Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceCard,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=140&q=80',
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Siska Amelia',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: BlackstoneTheme.textPrimary,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Premium Member',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: BlackstoneTheme.primaryGold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(color: BlackstoneTheme.borderSubtle, height: 1),
                  ),

                  // Alamat Lengkap
                  const Text(
                    'ALAMAT LENGKAP',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: BlackstoneTheme.textMuted),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Apartemen Sudirman Tower, 12B, Tower A\nJl. Jend. Sudirman No. 12, Jakarta Selatan',
                    style: TextStyle(fontSize: 13, height: 1.4, color: BlackstoneTheme.textPrimary),
                  ),

                  const SizedBox(height: 12),

                  // Jarak Tempuh
                  const Text(
                    'JARAK TEMPUH',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: BlackstoneTheme.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: const [
                      Icon(Icons.two_wheeler, size: 16, color: BlackstoneTheme.primaryGold),
                      SizedBox(width: 6),
                      Text(
                        '1.2 km (Sekitar 8 Menit)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // 2. AI STYLE REQUIREMENT
            const Text(
              'AI STYLE REQUIREMENT',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
                color: BlackstoneTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=120&q=80',
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Gentleman Cut',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: BlackstoneTheme.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: BlackstoneTheme.primaryGold.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'AI MATCH',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: BlackstoneTheme.primaryGold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '"Sesuaikan dengan bentuk wajah oval, berikan sedikit tekstur pada bagian atas."',
                              style: TextStyle(
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                                color: BlackstoneTheme.textSecondary,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildTag('MEDIUM FADE'),
                      const SizedBox(width: 8),
                      _buildTag('TEXTURED'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // 3. RINCIAN LAYANAN
            const Text(
              'RINCIAN LAYANAN',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
                color: BlackstoneTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BlackstoneTheme.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: BlackstoneTheme.borderSubtle),
              ),
              child: Column(
                children: [
                  _buildServiceDetailRow('Gentleman Cut', 'Durasi: 45 Menit', 'Rp 125.000'),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: BlackstoneTheme.borderSubtle, height: 1),
                  ),
                  _buildServiceDetailRow('Beard Trim', 'Durasi: 20 Menit', 'Rp 50.000'),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: BlackstoneTheme.borderSubtle, height: 1),
                  ),
                  _buildServiceDetailRow('Transport Fee', 'Home Service', 'Rp 25.000'),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: BlackstoneTheme.borderSubtle, height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Total Pendapatan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: BlackstoneTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Rp 200.000',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: BlackstoneTheme.primaryGold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 110),
          ],
        ),
      ),

      // 4. Bottom Action Bar
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: BlackstoneTheme.surface,
          border: Border(top: BorderSide(color: BlackstoneTheme.borderSubtle)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text(
                      'HUBUNGI',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Get.to(() => const BarberNavigationScreen()),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'MULAI NAVIGASI',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.near_me, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Text(
        title,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: BlackstoneTheme.textSecondary),
      ),
    );
  }

  Widget _buildServiceDetailRow(String name, String sub, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: const TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
            ),
          ],
        ),
        Text(
          price,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
        ),
      ],
    );
  }
}
