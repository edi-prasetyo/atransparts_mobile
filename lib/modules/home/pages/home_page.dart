import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_router.dart';
import '../../carts/controllers/cart_controller.dart';
import '../../categories/controllers/category_controller.dart';
import '../../categories/models/category_model.dart';
import '../../products/controllers/product_controller.dart';
import '../../products/widgets/product_card_widget.dart';
import '../controllers/home_controller.dart';
import '../widgets/distributor_benefit_card.dart';
import '../widgets/home_category_list.dart';
import '../widgets/home_promo_card.dart';
import '../widgets/home_section_header.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = ref.watch(homeControllerProvider);
    final categoriesAsync = ref.watch(homeCategoriesProvider);
    final productsAsync = ref.watch(latestProductsProvider);
    final isDistributor =
        ref.watch(authProvider.select((state) => state.role)).isDistributor;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header fixed (logo + pencarian) — cart selalu terlihat
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo-home.png',
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _showMessage(
                          context,
                          'Belum ada notifikasi baru',
                        ),
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      IconButton(
                        onPressed: () => context.push(AppRoutes.cart),
                        icon: const Icon(Icons.shopping_cart_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    readOnly: true,
                    onTap: () => _showMessage(
                      context,
                      'Pencarian produk akan segera dibuka',
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari oli, aki, kampas rem...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.muted,
                      ),
                      suffixIcon: Container(
                        margin: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.cardDark
                          : AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.muted.withValues(alpha: 0.2)
                              : AppColors.divider,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.muted.withValues(alpha: 0.2)
                              : AppColors.divider,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isDistributor) ...[
                            const DistributorBenefitCard(),
                            const SizedBox(height: 16),
                          ],
                          HomePromoCard(
                            promotion: controller.promotions.first,
                            onPressed: () => _showMessage(
                              context,
                              'Promo gratis ongkir dipilih',
                            ),
                          ),
                          const SizedBox(height: 20),
                          HomeSectionHeader(
                            title: 'Kategori',
                            onSeeAll: () =>
                                context.push(AppRoutes.categories),
                          ),
                          const SizedBox(height: 10),
                          categoriesAsync.when(
                            loading: () => const SizedBox(
                              height: 92,
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            error: (error, stackTrace) => SizedBox(
                              height: 92,
                              child: Center(
                                child: TextButton.icon(
                                  onPressed: () => ref.invalidate(
                                    homeCategoriesProvider,
                                  ),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text(
                                    'Kategori gagal dimuat. Coba lagi',
                                  ),
                                ),
                              ),
                            ),
                            data: (categories) {
                              return HomeCategoryList(
                                categories: categories,
                                onTap: (Category category) =>
                                    context.push(AppRoutes.categories),
                                onSeeAll: () =>
                                    context.push(AppRoutes.categories),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          HomeSectionHeader(
                            title: 'Produk',
                            onSeeAll: () =>
                                context.push(AppRoutes.products),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: productsAsync.when(
                      loading: () => const SliverToBoxAdapter(
                        child: SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                      error: (error, stackTrace) => SliverToBoxAdapter(
                        child: Center(
                          child: TextButton.icon(
                            onPressed: () =>
                                ref.invalidate(latestProductsProvider),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Produk gagal dimuat. Coba lagi'),
                          ),
                        ),
                      ),
                      data: (products) => products.isEmpty
                          ? const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(child: Text('Belum ada produk')),
                              ),
                            )
                          : SliverGrid(
                              delegate:
                                  SliverChildBuilderDelegate((context, index) {
                                final product = products[index];
                                return ProductCardWidget(
                                  product: product,
                                  onTap: () => context.push(
                                    '/products/detail/${product.id}',
                                  ),
                                  onAddToCart: () async {
                                    final added = await ref
                                        .read(cartProvider.notifier)
                                        .addItem(product);
                                    if (!context.mounted) return;
                                    _showMessage(
                                      context,
                                      added
                                          ? '${product.name} ditambahkan ke keranjang'
                                          : ref
                                              .read(cartProvider)
                                              .error
                                              .toString(),
                                    );
                                  },
                                );
                              }, childCount: products.length),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}