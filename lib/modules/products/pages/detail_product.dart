import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/floating_cart_button.dart';
import '../../../routes/app_router.dart';
import '../../carts/controllers/cart_controller.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_bottom_bar.dart';
import '../widgets/product_description_section.dart';
import '../widgets/product_detail_header.dart';
import '../widgets/product_price_section.dart';

class ProductDetailPage extends ConsumerWidget {
  final int productId;

  const ProductDetailPage({super.key, required this.productId});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productAsync = ref.watch(productDetailProvider(productId));

    return productAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Detail Produk')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: const Text('Detail Produk')),
        body: Center(
          child: TextButton.icon(
            onPressed: () {
              ref.invalidate(productPageProvider(1));
              ref.invalidate(productDetailProvider(productId));
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Produk gagal dimuat. Coba lagi'),
          ),
        ),
      ),
      data: (product) {
        return Scaffold(
          backgroundColor: isDark ? AppColors.dark : AppColors.background,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Stack(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ProductDetailHeader(product: product),
                                      const SizedBox(height: 16),
                                      ProductPriceSection(product: product),
                                      const SizedBox(height: 16),
                                      ProductDescriptionSection(
                                        description: product.description,
                                        specifications: product.specifications,
                                      ),
                                      const SizedBox(height: 24),
                                    ],
                                  ),
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    child: SafeArea(
                                      child: Material(
                                        color: Colors.black.withValues(alpha: 0.35),
                                        shape: const CircleBorder(),
                                        clipBehavior: Clip.antiAlias,
                                        child: IconButton(
                                          onPressed: () => context.pop(),
                                          icon: const Icon(
                                            Icons.arrow_back_ios_rounded,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ProductBottomBar(
                      onAddToCart: () async {
                        final added = await ref
                            .read(cartProvider.notifier)
                            .addItem(product);
                        if (!context.mounted) return;
                        _showMessage(
                          context,
                          added
                              ? '${product.name} ditambahkan ke keranjang'
                              : ref.read(cartProvider).error.toString(),
                        );
                      },
                      onBuyNow: () async {
                        final added = await ref
                            .read(cartProvider.notifier)
                            .addItem(product);
                        if (!context.mounted) return;
                        if (!added) {
                          _showMessage(
                            context,
                            ref.read(cartProvider).error.toString(),
                          );
                          return;
                        }
                        context.push(AppRoutes.checkout);
                      },
                    ),
                  ],
                ),
                const FloatingCartButton(bottom: 100),
              ],
            ),
          ),
        );
      },
    );
  }
}
