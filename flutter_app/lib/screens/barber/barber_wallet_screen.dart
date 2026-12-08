import 'package:flutter/material.dart';
import '../../config/theme.dart';

class BarberWalletScreen extends StatelessWidget {
  const BarberWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BlackstoneTheme.background,
      appBar: AppBar(
        backgroundColor: BlackstoneTheme.background,
        elevation: 0,
        title: const Text(
          'Dompet',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: BlackstoneTheme.textPrimary,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: BlackstoneTheme.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Total Pendapatan Hari Ini Hero Gold Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE5A93C), Color(0xFFF3C76F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TOTAL PENDAPATAN HARI INI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Rp 845.000',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'TARIK DANA',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.add, color: Colors.black, size: 22),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 2. Stats Row (Bulan Ini & Total Job)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: BlackstoneTheme.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'BULAN INI',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: BlackstoneTheme.textMuted),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Rp 12.4M',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: BlackstoneTheme.textPrimary),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '↑ 12% vs lalu',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BlackstoneTheme.success),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: BlackstoneTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: BlackstoneTheme.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'TOTAL JOB',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: BlackstoneTheme.textMuted),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '142 Selesai',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: BlackstoneTheme.textPrimary),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Target: 150/bln',
                          style: TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 3. RIWAYAT JOB (HARI INI) 6 SELESAI
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'RIWAYAT JOB (HARI INI)',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w800,
                    color: BlackstoneTheme.textSecondary,
                  ),
                ),
                Text(
                  '6 SELESAI',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: BlackstoneTheme.primaryGold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            _buildTransactionTile(
              avatar: 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=100&q=80',
              name: 'Ahmad Fauzi',
              serviceAndTime: 'Gentleman Cut • 10:30',
              amount: '+Rp 150.000',
            ),

            const SizedBox(height: 10),

            _buildTransactionTile(
              avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=100&q=80',
              name: 'Rian Pratama',
              serviceAndTime: 'Classic Cut • 12:00',
              amount: '+Rp 120.000',
            ),

            const SizedBox(height: 10),

            _buildTransactionTile(
              avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=100&q=80',
              name: 'Dimas Seto',
              serviceAndTime: 'Full Grooming • 13:45',
              amount: '+Rp 225.000',
            ),

            const SizedBox(height: 18),

            Center(
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'LIHAT SEMUA RIWAYAT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: BlackstoneTheme.textSecondary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile({
    required String avatar,
    required String name,
    required String serviceAndTime,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BlackstoneTheme.borderSubtle),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(avatar, width: 44, height: 44, fit: BoxFit.cover),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: BlackstoneTheme.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  serviceAndTime,
                  style: const TextStyle(fontSize: 11, color: BlackstoneTheme.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: BlackstoneTheme.success),
              ),
              const SizedBox(height: 2),
              const Text(
                'SELESAI',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: BlackstoneTheme.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
