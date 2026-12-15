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
      final paymentId = _extractPaymentId(response.data);
      if (paymentId == null) {
        throw const FormatException(
          'Response create order tidak memiliki payment id.',
        );
      }
      state = AsyncData(paymentId);
      return paymentId;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  int? _extractPaymentId(Object? response) {
    if (response is! Map) return null;
    final root = Map<String, dynamic>.from(response);
    final data = root['data'];
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final directId = _toInt(map['payment_id']) ?? _toInt(map['id']);
      if (directId != null) return directId;

      final payment = map['payment'];
      if (payment is Map) {
        return _toInt(Map<String, dynamic>.from(payment)['id']);
      }
    }
    return _toInt(root['payment_id']) ?? _toInt(root['id']);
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
  paymentId,
) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/payments/$paymentId');
  final responseData = response.data;
  if (responseData is! Map) {
    throw const FormatException(
      'Response detail pembayaran tidak memiliki struktur yang valid.',
    );
  }
  final root = Map<String, dynamic>.from(responseData);
  final data = root['data'] ?? root;
  if (data is! Map) {
    throw const FormatException(
      'Data detail pembayaran tidak memiliki struktur yang valid.',
    );
  }
  return PaymentDetail.fromJson(Map<String, dynamic>.from(data));
});
