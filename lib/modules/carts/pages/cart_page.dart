import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../routes/app_router.dart';
import '../controllers/cart_controller.dart';
import '../widgets/cart_bottom_bar.dart';
import '../widgets/cart_empty_widget.dart';
import '../widgets/cart_item_widget.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    ref.listen<CartState>(cartProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        _showMessage(context, next.error.toString());
      }
    });
    final cartItems = cartState.items;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.home);
            }
          },
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
        ),
        title: Text(
          'Keranjang${cartState.totalItems > 0 ? ' (${cartState.totalItems})' : ''}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: cartState.isLoading && cartItems.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : cartItems.isEmpty
          ? CartEmptyWidget(
              onStartShopping: () => context.go(AppRoutes.products),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return CartItemWidget(
                        item: item,
                        onIncrement: () => cartNotifier.increment(item.key),
                        onDecrement: () => cartNotifier.decrement(item.key),
                        onRemove: () async {
                          if (await cartNotifier.removeItem(item.key)) {
                            if (!context.mounted) return;
                            _showMessage(
                              context,
                              '${item.product.name} dihapus dari keranjang',
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
                CartBottomBar(
                  totalItems: cartState.totalItems,
                  totalPrice: cartState.totalPrice,
                  onCheckout: () {
                    context.push(AppRoutes.checkout);
                  },
                ),
              ],
            ),
    );
  }
}
