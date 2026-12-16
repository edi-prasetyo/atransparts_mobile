import 'package:flutter/material.dart';
import 'package:ming_cute_icons/ming_cute_icons.dart';

import '../../../core/theme/app_colors.dart';

class OrderTabBar extends StatelessWidget {
  final TabController tabController;
  final int pendingCount;
  final int processingCount;
  final int deliveredCount;
  final int finishedCount;
  final int cancelledCount;

  const OrderTabBar({
    super.key,
    required this.tabController,
    required this.pendingCount,
    required this.processingCount,
    required this.deliveredCount,
    required this.finishedCount,
    required this.cancelledCount,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabs = [
      _OrderTab(
        label: 'Pending',
        count: pendingCount,
        icon: MingCuteIcons.mgc_clock_line,
        color: AppColors.warning,
      ),
      _OrderTab(
        label: 'Diproses',
        count: processingCount,
        icon: MingCuteIcons.mgc_box_2_line,
        color: AppColors.primary,
      ),
      _OrderTab(
        label: 'Dikirim',
        count: deliveredCount,
        icon: MingCuteIcons.mgc_truck_line,
        color: AppColors.accent,
      ),
      _OrderTab(
        label: 'Selesai',
        count: finishedCount,
        icon: MingCuteIcons.mgc_check_circle_line,
        color: AppColors.success,
      ),
      _OrderTab(
        label: 'Batal',
        count: cancelledCount,
        icon: MingCuteIcons.mgc_close_circle_line,
        color: AppColors.danger,
      ),
    ];

    return Container(
      color: isDark ? AppColors.cardDark : AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: AnimatedBuilder(
        animation: tabController,
        builder: (context, _) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(tabs.length, (index) {
                return _buildStep(
                  context,
                  tabs[index],
                  index,
                  tabController.index,
                  tabs.length,
                  isDark,
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    _OrderTab tab,
    int index,
    int selectedIndex,
    int stepCount,
    bool isDark,
  ) {
    final isSelected = index == selectedIndex;
    final borderColor = isDark
        ? AppColors.muted.withValues(alpha: 0.25)
        : AppColors.divider;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => tabController.animateTo(index),
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 104,
          height: 82,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 38,
                child: Row(
                  children: [
                    if (index == 0)
                      const SizedBox(width: 8)
                    else
                      Expanded(child: Container(height: 2, color: borderColor)),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isSelected ? tab.color : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? tab.color : borderColor,
                        ),
                      ),
                      child: Icon(
                        tab.icon,
                        size: 19,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                  ? AppColors.muted
                                  : tab.color.withValues(alpha: 0.8)),
                      ),
                    ),
                    if (index == stepCount - 1)
                      const SizedBox(width: 8)
                    else
                      Expanded(child: Container(height: 2, color: borderColor)),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tab.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? tab.color
                          : (isDark ? AppColors.muted : Colors.grey[600]),
                    ),
                  ),
                  if (tab.count > 0) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? tab.color.withValues(alpha: 0.12)
                            : borderColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${tab.count}',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? tab.color
                              : (isDark ? Colors.white70 : Colors.grey[700]),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderTab {
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  const _OrderTab({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });
}
