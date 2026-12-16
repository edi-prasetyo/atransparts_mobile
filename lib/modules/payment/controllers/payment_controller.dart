import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bills/models/bill_model.dart';
import '../../checkout/controllers/checkout_controller.dart';
import '../../../core/services/network_service.dart';
import '../models/payment_model.dart';
import '../models/order_request.dart';

final selectedPaymentMethodProvider = StateProvider<PaymentMethod?>(
  (ref) => null,
);

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/payment-methods');
  final list =
      (response.data as List?)
          ?.map((e) => PaymentMethod.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [];
  return list;
});

final orderCreationProvider =
    StateNotifierProvider<OrderCreationNotifier, AsyncValue<int?>>((ref) {
      return OrderCreationNotifier(ref.read(dioProvider));
    });

class OrderCreationNotifier extends StateNotifier<AsyncValue<int?>> {
  OrderCreationNotifier(this._dio) : super(const AsyncData(null));

  final Dio _dio;

  Future<int?> create(CreateOrderRequest request) async {
    state = const AsyncLoading();
    try {
      final response = await _dio.post('/orders', data: request.toJson());
      final orderId = _extractOrderId(response.data);
      if (orderId == null) {
        throw const FormatException(
          'Response create order tidak memiliki order id.',
        );
      }
      state = AsyncData(orderId);
      return orderId;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  int? _extractOrderId(Object? response) {
    if (response is! Map) return null;
    final root = Map<String, dynamic>.from(response);
    final data = root['data'];
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final order = map['order'];
      if (order is Map) {
        final orderId = _toInt(Map<String, dynamic>.from(order)['id']);
        if (orderId != null) return orderId;
      }
      return _toInt(map['order_id']) ??
          _toInt(map['id']) ??
          _toInt(root['order_id']) ??
          _toInt(root['id']);
    }
    return _toInt(root['order_id']) ?? _toInt(root['id']);
  }

  int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

/// Saat user membayar tagihan tempo, set bill ini. Jika null, pembayaran
/// berasal dari checkout cart biasa.
final billPaymentProvider = StateProvider<BillModel?>((ref) => null);

/// Total amount yang dipakai di halaman select payment & pay.
/// Mengambil dari tagihan jika sedang bayar tagihan, atau dari checkout cart.
final paymentAmountProvider = Provider<int>((ref) {
  final bill = ref.watch(billPaymentProvider);
  if (bill != null) return bill.total;
  return ref.watch(checkoutSummaryProvider).total;
});

final paymentDetailProvider = FutureProvider.family<PaymentDetail, int>((
  ref,
  orderId,
) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/orders');
  final responseData = response.data;
  if (responseData is! Map) {
    throw const FormatException(
      'Response daftar pesanan tidak memiliki struktur yang valid.',
    );
  }
  final root = Map<String, dynamic>.from(responseData);
  final orders = root['data'];
  if (orders is! List) {
    throw const FormatException(
      'Response daftar pesanan tidak memiliki data list.',
    );
  }

  for (final item in orders) {
    if (item is! Map) continue;
    final order = Map<String, dynamic>.from(item);
    if (_toInt(order['id']) != orderId) continue;

    final rawPayments = order['payments'];
    if (rawPayments is! List || rawPayments.isEmpty) {
      throw StateError('Pesanan $orderId tidak memiliki detail pembayaran.');
    }
    final payment = rawPayments.first;
    if (payment is! Map) {
      throw const FormatException(
        'Detail pembayaran pada pesanan tidak memiliki struktur yang valid.',
      );
    }

    final paymentData = Map<String, dynamic>.from(payment);
    paymentData.addAll({
      'order_id': order['id'],
      'order_number': order['order_number'],
      'order_status': order['status'],
      'grand_total': order['grand_total'],
      'shipping_cost': order['shipping_cost'],
      'subtotal': order['subtotal'],
    });
    paymentData['amount'] ??= order['grand_total'];
    return PaymentDetail.fromJson(paymentData);
  }

  throw StateError('Pesanan $orderId tidak ditemukan.');
});

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
