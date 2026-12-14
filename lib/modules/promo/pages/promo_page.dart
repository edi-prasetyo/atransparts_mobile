import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class PromoPage extends StatelessWidget {
  const PromoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Promo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 48,
              color: AppColors.primary.withValues(alpha: 0.65),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada promo',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.muted : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}