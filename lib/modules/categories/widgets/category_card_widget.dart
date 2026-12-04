import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/category_model.dart';

class CategoryCardWidget extends StatelessWidget {
  final SparepartCategory category;
  final VoidCallback? onTap;
  final bool isExpanded;

  const CategoryCardWidget({
    super.key,
    required this.category,
    this.onTap,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final parentName = category.parent?.name;

    return Card(
      color: isDark ? AppColors.cardDark : AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark
              ? AppColors.muted.withValues(alpha: 0.2)
              : AppColors.divider,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: category.iconUrl == null
                    ? const Icon(
                        Icons.category_outlined,
                        color: AppColors.primary,
                      )
                    : ClipOval(
                        child: Image.network(
                          category.iconUrl!,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.category_outlined,
                                color: AppColors.primary,
                              ),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.ink,
                      ),
                    ),
                    if (parentName != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        parentName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '${category.childrenCount} subkategori'
                      '  ·  ${category.sparepartsCount} produk',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  isExpanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: AppColors.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
