import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/network_service.dart';
import '../models/order_model.dart';

final ordersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final response = await ref.read(dioProvider).get('/orders');
  final responseData = response.data;
  if (responseData is! Map) {
    throw const FormatException(
      'Response daftar pesanan tidak memiliki struktur yang valid.',
    );
  }

  final root = Map<String, dynamic>.from(responseData);
  final rawOrders = root['data'];
  if (rawOrders is! List) {
    throw const FormatException(
      'Response daftar pesanan tidak memiliki data list.',
    );
  }

  return rawOrders
      .whereType<Map>()
      .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
      .toList();
});

final orderDetailProvider = FutureProvider.family<OrderModel?, int>((
  ref,
  id,
) async {
  final orders = await ref.watch(ordersProvider.future);
  for (final order in orders) {
    if (order.id == id) return order;
  }
  return null;
});

final pendingOrdersProvider = Provider<AsyncValue<List<OrderModel>>>((ref) {
  return ref
      .watch(ordersProvider)
      .whenData(
        (orders) => orders
            .where((order) => order.status == OrderStatus.pending)
            .toList(),
      );
});

final deliveredOrdersProvider = Provider<AsyncValue<List<OrderModel>>>((ref) {
  return ref
      .watch(ordersProvider)
      .whenData(
        (orders) => orders
            .where((order) => order.status == OrderStatus.delivered)
            .toList(),
      );
});

final finishedOrdersProvider = Provider<AsyncValue<List<OrderModel>>>((ref) {
  return ref
      .watch(ordersProvider)
      .whenData(
        (orders) => orders
            .where((order) => order.status == OrderStatus.finished)
            .toList(),
      );
});

final cancelledOrdersProvider = Provider<AsyncValue<List<OrderModel>>>((ref) {
  return ref
      .watch(ordersProvider)
      .whenData(
        (orders) => orders
            .where((order) => order.status == OrderStatus.cancelled)
            .toList(),
      );
});
