import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/floating_cart_button.dart';
import '../../carts/controllers/cart_controller.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';
import '../widgets/product_card_widget.dart';
import '../widgets/product_filter_bar.dart';

class ProductPage extends ConsumerStatefulWidget {
  const ProductPage({super.key});

  @override
  ConsumerState<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends ConsumerState<ProductPage> {
  String? _selectedCategory;
  String? _selectedBrand;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  final List<ProductModel> _loadedProducts = [];
  int _nextPage = 2;
  bool _hasMorePages = true;
  bool _isLoadingMore = false;
  Object? _loadMoreError;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients ||
        _isLoadingMore ||
        _loadMoreError != null ||
        _scrollController.position.extentAfter > 250) {
      return;
    }
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMorePages) return;

    final requestedPage = _nextPage;
    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final response = await ref.read(
        productPageProvider(requestedPage).future,
      );
      if (!mounted) return;
      setState(() {
        _loadedProducts.addAll(response.data);
        _nextPage = response.currentPage + 1;
        _hasMorePages = response.hasNextPage;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreError = error;
      });
    }
  }

  void _refresh() {
    _loadedProducts.clear();
    _nextPage = 2;
    _hasMorePages = true;
    _loadMoreError = null;
    ref.invalidate(productPageProvider(1));
  }

  List<ProductModel> _filterProducts(List<ProductModel> products) {
    return products.where((product) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.brandName.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == null ||
          product.categoryName == _selectedCategory;
      final matchesBrand =
          _selectedBrand == null || product.brandName == _selectedBrand;
      return matchesSearch && matchesCategory && matchesBrand;
    }).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageAsync = ref.watch(productPageProvider(1));

    return pageAsync.when(
      loading: () => Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          ),
          title: const Text(
            'Produk',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          ),
          title: const Text(
            'Produk',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Produk gagal dimuat.'),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ),
      data: (page) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              !_scrollController.hasClients ||
              _isLoadingMore ||
              _loadMoreError != null ||
              _scrollController.position.maxScrollExtent > 0) {
            return;
          }
          _loadMore();
        });

        final allProducts = <ProductModel>[...page.data, ..._loadedProducts];
        final filteredProducts = _filterProducts(allProducts);

        return Scaffold(
          backgroundColor: isDark ? AppColors.dark : AppColors.background,
          appBar: AppBar(
            // leading: IconButton(
            //   onPressed: () => context.pop(),
            //   icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
            // ),
            title: const Text(
              'Produk',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          decoration: InputDecoration(
                            hintText: 'Cari produk...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.muted,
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
                        const SizedBox(height: 12),
                        ProductFilterBar(
                          selectedCategory: _selectedCategory,
                          selectedBrand: _selectedBrand,
                          onFilterTap: () {
                            _showFilterModal(allProducts);
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          '${filteredProducts.length} produk',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.ink,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = null;
                              _selectedBrand = null;
                            });
                          },
                          icon: const Icon(
                            Icons.clear_rounded,
                            size: 14,
                            color: AppColors.muted,
                          ),
                          label: const Text(
                            'Reset',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filteredProducts.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 48,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Produk tidak ditemukan',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark
                                        ? AppColors.muted
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: filteredProducts.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.68,
                                ),
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];
                              return ProductCardWidget(
                                product: product,
                                onTap: () {
                                  context.push(
                                    '/products/detail/${product.id}',
                                  );
                                },
                                onAddToCart: () async {
                                  final added = await ref
                                      .read(cartProvider.notifier)
                                      .addItem(product);
                                  _showMessage(
                                    added
                                        ? '${product.name} ditambahkan ke keranjang'
                                        : ref
                                              .read(cartProvider)
                                              .error
                                              .toString(),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                  if (_loadMoreError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton.icon(
                        onPressed: _loadMore,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text(
                          'Produk berikutnya gagal dimuat. Coba lagi',
                        ),
                      ),
                    )
                  else if (_isLoadingMore)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const FloatingCartButton(),
            ],
          ),
        );
      },
    );
  }

  void _showFilterModal(List<ProductModel> products) {
    final categories = products
        .map((p) => p.categoryName)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    final brands = products
        .map((p) => p.brandName)
        .where((b) => b.isNotEmpty)
        .toSet()
        .toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter Produk',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kategori',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return FilterChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (selected) {
                        setModalState(() {
                          _selectedCategory = selected ? cat : null;
                        });
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Brand',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: brands.map((brand) {
                    final isSelected = _selectedBrand == brand;
                    return FilterChip(
                      label: Text(brand),
                      selected: isSelected,
                      onSelected: (selected) {
                        setModalState(() {
                          _selectedBrand = selected ? brand : null;
                        });
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      setState(() {});
                      Navigator.pop(context);
                    },
                    child: const Text('Terapkan Filter'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
