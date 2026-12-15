import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../routes/app_router.dart';
import '../../../core/widgets/custom_button.dart';
import '../../checkout/controllers/checkout_controller.dart';
import '../controllers/payment_controller.dart';
import '../models/payment_model.dart';
import '../models/order_request.dart';
import '../widgets/payment_method_item.dart';

class SelectPaymentPage extends ConsumerWidget {
  const SelectPaymentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedMethod = ref.watch(selectedPaymentMethodProvider);
    final total = ref.watch(paymentAmountProvider);
    final orderCreation = ref.watch(orderCreationProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
        ),
        title: const Text(
          'Pilih Pembayaran',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildList(context, ref, isDark, selectedMethod, total),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selectedMethod != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedMethod.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          _formatPrice(total),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  CustomButton(
                    text: 'Lanjutkan',
                    isLoading: orderCreation.isLoading,
                    onPressed: selectedMethod == null || orderCreation.isLoading
                        ? null
                        : () => _createOrder(context, ref, selectedMethod),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createOrder(
    BuildContext context,
    WidgetRef ref,
    PaymentMethod method,
  ) async {
    final address = ref.read(checkoutAddressProvider);
    final items = ref.read(checkoutItemsProvider);
    final summary = ref.read(checkoutSummaryProvider);

    if (address == null) {
      _showMessage(context, 'Alamat pengiriman belum dipilih.');
      return;
    }
    if (items.isEmpty) {
      _showMessage(context, 'Tidak ada produk untuk dibuatkan pesanan.');
      return;
    }

    final request = CreateOrderRequest(
      customerAddressId: address.id,
      paymentMethodType: method.orderPaymentType,
      paymentMethodCode: method.orderPaymentType == 'payment_gateway'
          ? method.code ?? method.id
          : null,
      customerName: address.recipientName,
      customerPhone: address.phoneNumber,
      shippingCost: summary.shippingCost,
      items: items
          .map(
            (item) => CreateOrderItem(
              productId: item.productId,
              quantity: item.quantity,
            ),
          )
          .toList(),
    );

    final paymentId = await ref
        .read(orderCreationProvider.notifier)
        .create(request);
    if (!context.mounted) return;

    if (paymentId == null) {
      final error = ref.read(orderCreationProvider).error;
      _showMessage(context, _orderErrorMessage(error));
      return;
    }

    context.push('${AppRoutes.pay}?id=$paymentId');
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  String _orderErrorMessage(Object? error) {
    if (error == null) return 'Gagal membuat pesanan.';
    return 'Gagal membuat pesanan: $error';
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    bool isDark,
    PaymentMethod? selectedMethod,
    int total,
  ) {
    return ref
        .watch(paymentMethodsProvider)
        .when(
          data: (apiMethods) {
            final methods = apiMethods.where((m) => m.isActive).toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.muted.withValues(alpha: 0.18)
                          : AppColors.divider,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.muted
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatPrice(total),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Metode Pembayaran',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih metode yang tersedia untuk melanjutkan pembayaran.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.muted : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 14),
                _buildMethodGroups(methods, selectedMethod, isDark, ref),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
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
                  'Gagal memuat metode pembayaran',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.muted : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.refresh(paymentMethodsProvider),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        );
  }

  Widget _buildMethodGroups(
    List<PaymentMethod> methods,
    PaymentMethod? selectedMethod,
    bool isDark,
    WidgetRef ref,
  ) {
    final groups = <String, List<PaymentMethod>>{};
    for (final m in methods) {
      final key = m.type?.trim().isNotEmpty == true
          ? m.type!.trim()
          : '__other__';
      groups.putIfAbsent(key, () => []).add(m);
    }
    for (final key in groups.keys) {
      groups[key]!.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    final orderedTypes = groups.keys.toList();
    if (orderedTypes.isEmpty) {
      return const Center(child: Text('Tidak ada metode pembayaran tersedia.'));
    }

    return Column(
      children: [
        for (var i = 0; i < orderedTypes.length; i++) ...[
          Builder(
            builder: (context) {
              final type = orderedTypes[i];
              final typeMethods = groups[type]!;
              final firstMethod = typeMethods.first;
              final isSelectedType = selectedMethod?.type?.trim() == type;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? AppColors.muted.withValues(alpha: 0.18)
                        : AppColors.divider,
                  ),
                ),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: firstMethod.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        firstMethod.icon,
                        size: 21,
                        color: firstMethod.color,
                      ),
                    ),
                    title: Text(
                      firstMethod.displayTypeLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      '${typeMethods.length} metode',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.muted : Colors.grey[600],
                      ),
                    ),
                    initiallyExpanded: i == 0 || isSelectedType,
                    iconColor: AppColors.primary,
                    collapsedIconColor: AppColors.muted,
                    children: [
                      for (final method in typeMethods)
                        PaymentMethodItem(
                          method: method,
                          isSelected: selectedMethod?.id == method.id,
                          onTap: () {
                            ref
                                    .read(
                                      selectedPaymentMethodProvider.notifier,
                                    )
                                    .state =
                                method;
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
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
