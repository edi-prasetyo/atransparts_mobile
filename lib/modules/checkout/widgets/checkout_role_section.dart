import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_role.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/role/role_policy.dart';
import '../../../core/theme/app_colors.dart';

/// Menampilkan benefit & mode pembayaran sesuai peran pengguna.
///
/// Pemilihan tampilan dilakukan di satu tempat (switch terpusat) agar
/// perbedaan entitas tidak tersebar sebagai `if (role == ...)` di UI.
class CheckoutRoleSection extends ConsumerWidget {
  const CheckoutRoleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final role = ref.watch(authProvider.select((state) => state.role));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: switch (role) {
        UserRole.distributor => _buildDistributor(isDark),
        _ => _buildCustomer(isDark),
      },
    );
  }

  Widget _buildCustomer(bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.payments_outlined, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                RolePolicy.paymentModeLabel(UserRole.customer),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Pembayaran langsung, gratis poin setiap pembelian.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.muted : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDistributor(bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.receipt_long_outlined,
            size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                RolePolicy.paymentModeLabel(UserRole.distributor),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Harga khusus distributor, pembayaran tempo via efaktur, '
                'dan benefit poin lebih besar.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.muted : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}