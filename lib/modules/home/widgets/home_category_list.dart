import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../categories/models/category_model.dart';

class HomeCategoryList extends StatelessWidget {
  final List<SparepartCategory> categories;
  final ValueChanged<SparepartCategory> onTap;
  final VoidCallback onSeeAll;

  const HomeCategoryList({
    super.key,
    required this.categories,
    required this.onTap,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length + 1,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 92,
        mainAxisSpacing: 10,
        crossAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final isSeeAll = index == categories.length;
        final iconUrl = isSeeAll ? null : categories[index].iconUrl;
        return InkWell(
          onTap: isSeeAll ? onSeeAll : () => onTap(categories[index]),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: iconUrl != null && iconUrl.isNotEmpty
                    ? Image.network(
                        iconUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          isSeeAll
                              ? Icons.apps_rounded
                              : Icons.category_outlined,
                          size: 28,
                          color: AppColors.primary,
                        ),
                      )
                    : Icon(
                        isSeeAll ? Icons.apps_rounded : Icons.category_outlined,
                        size: 28,
                        color: AppColors.primary,
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                isSeeAll ? 'Lainnya' : categories[index].name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
