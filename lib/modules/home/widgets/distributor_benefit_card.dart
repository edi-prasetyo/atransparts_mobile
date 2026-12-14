import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class DistributorBenefitCard extends StatelessWidget {
  final int limit;
  final int point;
  final int voucher;

  const DistributorBenefitCard({
    super.key,
    this.limit = 2000000,
    this.point = 2500,
    this.voucher = 35000,
  });

  String _format(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final reverseIndex = text.length - i;
      buffer.write(text[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write('.');
    }
    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          _item(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Limit',
            value: _format(limit),
            isDark: isDark,
          ),
          _divider(isDark),
          _item(
            icon: Icons.stars_rounded,
            label: 'Point',
            value: point.toString(),
            isDark: isDark,
          ),
          _divider(isDark),
          _item(
            icon: Icons.confirmation_num_outlined,
            label: 'Voucher',
            value: _format(voucher),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.muted : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) => Container(
        width: 1,
        height: 36,
        color: isDark
            ? AppColors.muted.withValues(alpha: 0.2)
            : AppColors.divider,
      );
}