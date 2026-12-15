import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../routes/app_router.dart';
import '../../../core/widgets/custom_button.dart';
import '../controllers/payment_controller.dart';
import '../models/payment_model.dart';
import '../widgets/payment_detail_card.dart';
import '../widgets/payment_instructions_widget.dart';
import '../widgets/payment_timer_widget.dart';

class PayPage extends ConsumerWidget {
  const PayPage({super.key, required this.paymentId});

  final int paymentId;

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final detailAsync = ref.watch(paymentDetailProvider(paymentId));

    return detailAsync.when(
      loading: () => Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        appBar: AppBar(title: const Text('Pembayaran')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        appBar: AppBar(title: const Text('Pembayaran')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: isDark ? AppColors.muted : Colors.grey[600],
                ),
                const SizedBox(height: 8),
                Text(
                  'Detail pembayaran gagal dimuat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.muted : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.invalidate(paymentDetailProvider(paymentId)),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (detail) => _buildPage(context, ref, isDark, detail),
    );
  }

  Widget _buildPage(
    BuildContext context,
    WidgetRef ref,
    bool isDark,
    PaymentDetail detail,
  ) {
    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
        ),
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                if (detail.expiredAt != null)
                  PaymentTimerWidget(
                    expiredAt: detail.expiredAt!,
                    onExpired: () {
                      _showMessage(context, 'Waktu pembayaran telah habis');
                    },
                  ),
                if (detail.expiredAt != null) const SizedBox(height: 16),
                if (detail.isVirtualAccount)
                  PaymentDetailCard(
                    vaNumber: detail.vaNumber!,
                    totalAmount: detail.grandTotal,
                    onCopy: () {
                      Clipboard.setData(ClipboardData(text: detail.vaNumber!));
                      _showMessage(context, 'Nomor VA disalin');
                    },
                  )
                else
                  _buildPaymentCodeCard(context, isDark, detail),
                const SizedBox(height: 16),
                PaymentInstructionsWidget(
                  paymentMethodName: detail.paymentMethodName,
                ),
                const SizedBox(height: 16),
                _buildRincianWidget(isDark, detail),
                const SizedBox(height: 24),
              ],
            ),
          ),
          _buildBottomBar(context, ref, isDark),
        ],
      ),
    );
  }

  Widget _buildPaymentCodeCard(
    BuildContext context,
    bool isDark,
    PaymentDetail detail,
  ) {
    final code = detail.vaNumber ?? detail.checkoutUrl ?? detail.orderNumber;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kode Pembayaran',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.muted : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  code,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: isDark ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: code));
                  _showMessage(context, 'Kode pembayaran disalin');
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: isDark
                ? AppColors.muted.withValues(alpha: 0.2)
                : AppColors.divider,
          ),
          const SizedBox(height: 12),
          _buildMethodRow(isDark, detail),
          const SizedBox(height: 8),
          _buildAmountRow(isDark, detail),
        ],
      ),
    );
  }

  Widget _buildMethodRow(bool isDark, PaymentDetail detail) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Metode',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.muted : Colors.grey[600],
          ),
        ),
        Text(
          detail.paymentMethodName,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountRow(bool isDark, PaymentDetail detail) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Total Pembayaran',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.muted : Colors.grey[600],
          ),
        ),
        Text(
          _formatPrice(detail.grandTotal),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildRincianWidget(bool isDark, PaymentDetail detail) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rincian Pembayaran',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          _buildRow(
            label: 'Subtotal',
            value: _formatPrice(detail.subtotal),
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _buildRow(
            label: 'Ongkos Kirim',
            value: _formatPrice(detail.shippingCost),
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: isDark
                ? AppColors.muted.withValues(alpha: 0.2)
                : AppColors.divider,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              Text(
                _formatPrice(detail.grandTotal),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.muted : Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, WidgetRef ref, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surface,
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.muted.withValues(alpha: 0.2)
                : AppColors.divider,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Kembali',
                variant: CustomButtonVariant.outline,
                onPressed: () {
                  context.pop();
                  context.pop();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomButton(
                text: 'Cek Status',
                onPressed: () => _checkStatus(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkStatus(BuildContext context, WidgetRef ref) async {
    ref.invalidate(paymentDetailProvider(paymentId));
    try {
      final detail = await ref.read(paymentDetailProvider(paymentId).future);
      if (!context.mounted) return;
      if (detail.status == 'paid') {
        context.go(AppRoutes.orders);
        return;
      }
      _showMessage(context, 'Status: ${_statusLabel(detail.status)}');
    } catch (_) {
      if (!context.mounted) return;
      _showMessage(context, 'Status pembayaran gagal diperiksa.');
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'paid':
        return 'Sudah dibayar';
      case 'expired':
        return 'Kadaluarsa';
      case 'failed':
        return 'Gagal';
      default:
        return 'Menunggu pembayaran';
    }
  }

  String _formatPrice(int price) {
    final text = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final reverseIndex = text.length - i;
      buffer.write(text[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write('.');
    }
    return 'Rp$buffer';
  }
}
