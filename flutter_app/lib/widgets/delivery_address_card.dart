import 'package:flutter/material.dart';
import '../config/theme.dart';

class DeliveryAddressCard extends StatelessWidget {
  final String title;
  final String details;
  final VoidCallback? onEditTap;

  const DeliveryAddressCard({
    super.key,
    required this.title,
    required this.details,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BlackstoneTheme.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BlackstoneTheme.borderSubtle, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Home Icon in rounded square
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: BlackstoneTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.home_outlined,
              color: BlackstoneTheme.primaryGold,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          // Address Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: BlackstoneTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  details,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BlackstoneTheme.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right,
            color: BlackstoneTheme.textMuted,
            size: 20,
          ),
        ],
      ),
    );
  }
}
