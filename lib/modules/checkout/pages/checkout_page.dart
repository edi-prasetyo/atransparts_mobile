import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../routes/app_router.dart';
import '../../profile/controllers/address_controller.dart';
import '../../profile/models/address_model.dart';
import '../../profile/pages/addresses/address_page.dart';
import '../controllers/checkout_controller.dart';
import '../models/checkout_model.dart';
import '../widgets/checkout_address_widget.dart';
import '../widgets/checkout_bottom_bar.dart';
import '../widgets/checkout_item_widget.dart';
import '../widgets/checkout_role_section.dart';
import '../widgets/checkout_summary_widget.dart';

class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checkoutItems = ref.watch(checkoutItemsProvider);
    final summary = ref.watch(checkoutSummaryProvider);
    final manualAddress = ref.watch(checkoutAddressProvider);
    final savedAddressesAsync = ref.watch(addressListProvider);
    final savedAddresses = savedAddressesAsync.valueOrNull;
    final address =
        manualAddress ??
        (savedAddresses == null ? null : _defaultSavedAddress(savedAddresses));

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.cart);
            }
          },
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              children: [
                CheckoutAddressWidget(
                  address: address,
                  onEdit: () {
                    _showAddressSheet(context, ref);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Produk Dipesan (${checkoutItems.length})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                ...checkoutItems.map((item) => CheckoutItemWidget(item: item)),
                const SizedBox(height: 16),
                Text(
                  'Ringkasan Pembayaran',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                CheckoutSummaryWidget(summary: summary),
                const SizedBox(height: 16),
                const CheckoutRoleSection(),
                const SizedBox(height: 24),
              ],
            ),
          ),
          CheckoutBottomBar(
            totalPrice: summary.total,
            onCheckout: () {
              if (address == null) {
                _showMessage(
                  context,
                  'Tambahkan alamat pengiriman terlebih dahulu',
                );
                return;
              }
              ref.read(checkoutAddressProvider.notifier).state = address;
              context.push(AppRoutes.selectPayment);
            },
          ),
        ],
      ),
    );
  }

  CheckoutAddress? _defaultSavedAddress(List<AddressModel> addresses) {
    if (addresses.isEmpty) return null;
    final defaultAddresses = addresses.where((address) => address.isDefault);
    final selectedAddress = defaultAddresses.isNotEmpty
        ? defaultAddresses.first
        : addresses.first;
    return CheckoutAddress.fromSavedAddress(selectedAddress);
  }

  Future<void> _showAddressSheet(BuildContext context, WidgetRef ref) async {
    final selectedAddress = await showModalBottomSheet<AddressModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height,
        child: AddressPage(
          onAddressSelected: (address) {
            Navigator.of(sheetContext).pop(address);
          },
        ),
      ),
    );

    if (selectedAddress != null) {
      ref.read(checkoutAddressProvider.notifier).state =
          CheckoutAddress.fromSavedAddress(selectedAddress);
    }
  }
}
