import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/category_controller.dart';
import '../models/category_model.dart';
import '../widgets/category_card_widget.dart';

class CategoryDetailPage extends ConsumerWidget {
  final int categoryId;

  const CategoryDetailPage({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  onPressed: () => context.pop(),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (page) {
        Category? category;
        for (final item in page.data) {
          if (item.id == categoryId) {
            category = item;
            break;
          }
        }

        if (category == null) {
          return Scaffold(
            backgroundColor: isDark ? AppColors.dark : AppColors.background,
            appBar: AppBar(
              title: const Text('Kategori tidak ditemukan'),
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
              ),
            ),
            body: const Center(child: Text('Kategori tidak ditemukan.')),
          );
        }

        final children = page.data
            .where((item) => item.parentId == categoryId)
            .toList();

        return Scaffold(
          backgroundColor: isDark ? AppColors.dark : AppColors.background,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
            ),
            title: Text(
              category.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: category.iconUrl == null
                    ? const Icon(
                        Icons.category_outlined,
                        color: AppColors.primary,
                      )
                    : ClipOval(
                        child: Image.network(
                          category.iconUrl!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.category_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                category.name,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              if (category.slug.isNotEmpty)
                Text(
                  category.slug,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.muted,
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                '${category.childrenCount} subkategori  ·  ${category.productsCount} produk',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Subkategori',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              if (children.isEmpty)
                const Text(
                  'Tidak ada subkategori.',
                  style: TextStyle(color: AppColors.muted),
                )
              else
                ...children.map(
                  (child) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CategoryCardWidget(category: child),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
