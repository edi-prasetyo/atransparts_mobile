import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/category_controller.dart';
import '../models/category_model.dart';
import '../widgets/category_card_widget.dart';

class CategoryPage extends ConsumerStatefulWidget {
  const CategoryPage({super.key});

  @override
  ConsumerState<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends ConsumerState<CategoryPage> {
  final ScrollController _scrollController = ScrollController();
  final List<Category> _loadedCategories = [];
  final Set<int> _expandedCategoryIds = {};
  int _nextPage = 2;
  bool _hasMorePages = true;
  bool _isLoadingMore = false;
  Object? _loadMoreError;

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
      final response = await ref.read(categoryPageProvider(requestedPage).future);
      if (!mounted) return;
      setState(() {
        _loadedCategories.addAll(response.data);
        _nextPage = response.meta.currentPage + 1;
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
    _loadedCategories.clear();
    _expandedCategoryIds.clear();
    _nextPage = 2;
    _hasMorePages = true;
    _loadMoreError = null;
    ref.invalidate(categoryPageProvider(1));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageAsync = ref.watch(categoryPageProvider(1));

    return pageAsync.when(
      loading: () => Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: isDark ? AppColors.dark : AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 44,
                  color: AppColors.muted,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kategori gagal dimuat. Periksa koneksi lalu coba lagi.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _refresh,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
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

        final allCategories = <Category>[...page.data, ..._loadedCategories];
        final mainCategories =
            allCategories.where((category) => category.parentId == null).toList();
        final childrenByParent = <int, List<Category>>{};
        for (final category in allCategories) {
          final parentId = category.parentId;
          if (parentId != null) {
            childrenByParent.putIfAbsent(parentId, () => []).add(category);
          }
        }
        final hasMore =
            _loadedCategories.isEmpty ? page.hasNextPage : _hasMorePages;

        return Scaffold(
          backgroundColor: isDark ? AppColors.dark : AppColors.background,
          appBar: AppBar(
            title: const Text(
              'Kategori Suku Cadang',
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
          body: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Kategori utama · ${mainCategories.length}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
              for (final category in mainCategories) ...[
                CategoryCardWidget(
                  category: category,
                  isExpanded: _expandedCategoryIds.contains(category.id),
                  onTap: category.childrenCount == 0
                      ? null
                      : () {
                          setState(() {
                            if (_expandedCategoryIds.contains(category.id)) {
                              _expandedCategoryIds.remove(category.id);
                            } else {
                              _expandedCategoryIds.add(category.id);
                            }
                          });
                        },
                ),
                if (_expandedCategoryIds.contains(category.id)) ...[
                  for (final child
                      in childrenByParent[category.id] ??
                          const <Category>[])
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: CategoryCardWidget(category: child),
                    ),
                  if (childrenByParent[category.id]?.isEmpty ?? true)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 0, 8),
                      child: Text(
                        hasMore
                            ? 'Gulir ke bawah untuk memuat subkategori.'
                            : 'Subkategori belum tersedia.',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ],
              if (_loadMoreError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton.icon(
                    onPressed: _loadMore,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text(
                      'Kategori berikutnya gagal dimuat. Coba lagi',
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
        );
      },
    );
  }
}
