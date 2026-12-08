import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme.dart';
import '../models/barber_model.dart';

class BarberCard extends StatelessWidget {
  final BarberModel barber;
  final bool isRecommended;
  final VoidCallback? onTap;

  const BarberCard({
    super.key,
    required this.barber,
    this.isRecommended = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BlackstoneTheme.borderSubtle, width: 1),
      ),
      child: Stack(
        children: [
          // Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row with Avatar and details
                Row(
                  children: [
                    // Avatar with online green status dot
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: CachedNetworkImage(
                            imageUrl: barber.avatarUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: BlackstoneTheme.surfaceElevated,
                              child: const Icon(Icons.person, color: BlackstoneTheme.primaryGold),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: BlackstoneTheme.surfaceElevated,
                              child: const Icon(Icons.person, color: BlackstoneTheme.primaryGold),
                            ),
                          ),
                        ),
                        if (barber.isOnline)
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: BlackstoneTheme.success,
                                shape: BoxShape.circle,
                                border: Border.all(color: BlackstoneTheme.surfaceCard, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    // Names and reviews
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            barber.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: BlackstoneTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${barber.title} • ${barber.experienceYears} years exp.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: BlackstoneTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star, size: 14, color: BlackstoneTheme.primaryGold),
                              const SizedBox(width: 4),
                              Text(
                                '${barber.rating} (${barber.totalReviews}+ Home Services)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: BlackstoneTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Divider
                Container(
                  height: 1,
                  color: BlackstoneTheme.borderSubtle,
                ),
                const SizedBox(height: 12),
                // Bottom row: Transport fee and distance
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TRANSPORT FEE',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.w600,
                            color: BlackstoneTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rp ${barber.transportFee.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: BlackstoneTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.two_wheeler, size: 16, color: BlackstoneTheme.primaryGold),
                        const SizedBox(width: 6),
                        Text(
                          barber.distanceText,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BlackstoneTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Recommended Gold Badge
          if (isRecommended)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: const BoxDecoration(
                  color: BlackstoneTheme.primaryGold,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: const Text(
                  'RECOMMENDED',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
