import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../routes/app_router.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';
import '../widgets/order_card_widget.dart';
import '../widgets/order_empty_widget.dart';
import '../widgets/order_tab_bar.dart';

class OrderPage extends ConsumerStatefulWidget {
  const OrderPage({super.key});

  @override
  ConsumerState<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends ConsumerState<OrderPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: Navigator.of(context).canPop()
            ? IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
              )
            : null,
        title: const Text(
          'Pesanan Saya',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ordersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 8),
                    const Text('Daftar pesanan gagal dimuat.'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => ref.invalidate(ordersProvider),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
              data: (orders) => _buildTabs(context, orders),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(BuildContext context, List<OrderModel> orders) {
    final pendingOrders = orders
        .where((order) => order.status == OrderStatus.pending)
        .toList();
    final processingOrders = orders
        .where((order) => order.status == OrderStatus.processing)
        .toList();
    final deliveredOrders = orders
        .where((order) => order.status == OrderStatus.delivered)
        .toList();
    final finishedOrders = orders
        .where((order) => order.status == OrderStatus.finished)
        .toList();
    final cancelledOrders = orders
        .where((order) => order.status == OrderStatus.cancelled)
        .toList();
    final ordersList = [
      pendingOrders,
      processingOrders,
      deliveredOrders,
      finishedOrders,
      cancelledOrders,
    ];
    final emptyMessages = [
      'Belum ada pesanan pending',
      'Belum ada pesanan diproses',
      'Belum ada pesanan dikirim',
      'Belum ada pesanan selesai',
      'Tidak ada pesanan dibatalkan',
    ];

    return Column(
      children: [
        OrderTabBar(
          tabController: _tabController,
          pendingCount: pendingOrders.length,
          processingCount: processingOrders.length,
          deliveredCount: deliveredOrders.length,
          finishedCount: finishedOrders.length,
          cancelledCount: cancelledOrders.length,
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: List.generate(5, (index) {
              final tabOrders = ordersList[index];
              if (tabOrders.isEmpty) {
                return OrderEmptyWidget(
                  message: emptyMessages[index],
                  onStartShopping: () => context.go(AppRoutes.products),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                itemCount: tabOrders.length,
                itemBuilder: (context, index) {
                  final order = tabOrders[index];
                  return OrderCardWidget(
                    order: order,
                    onTap: () {
                      context.push('/orders/detail/${order.id}');
                    },
                  );
                },
              );
            }),
          ),
        ),
      ],
    );
  }
}
