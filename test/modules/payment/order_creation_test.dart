import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/modules/payment/controllers/payment_controller.dart';
import 'package:atransparts/modules/payment/models/order_request.dart';
import 'package:atransparts/core/services/network_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  test('loads payment detail from the selected order', () async {
    String? requestPath;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = _StaticAdapter((options) {
        requestPath = options.path;
        return ResponseBody.fromString(
          jsonEncode({
            'data': [
              {
                'id': 7,
                'order_number': 'ORD-7',
                'status': 'pending_payment',
                'subtotal': 935000,
                'shipping_cost': 20000,
                'grand_total': 955000,
                'payments': [
                  {
                    'id': 2,
                    'payment_type': 'bank_transfer',
                    'payment_channel': 'bca',
                    'amount': 955000,
                    'status': 'pending',
                    'va_number': '123456789',
                    'bank_name': 'bca',
                    'created_at': '2026-12-15T17:32:33.000000Z',
                  },
                ],
              },
            ],
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });
    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final detail = await container.read(paymentDetailProvider(7).future);

    expect(requestPath, '/orders');
    expect(detail.id, 2);
    expect(detail.orderId, 7);
    expect(detail.orderNumber, 'ORD-7');
    expect(detail.grandTotal, 955000);
    expect(detail.vaNumber, '123456789');
  });

  test('posts create order request to /orders', () async {
    String? requestPath;
    Map<String, dynamic>? requestBody;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = _StaticAdapter((options) {
        requestPath = options.path;
        final data = options.data;
        requestBody = data is String
            ? jsonDecode(data) as Map<String, dynamic>
            : Map<String, dynamic>.from(data as Map);
        return ResponseBody.fromString(
          jsonEncode({
            'data': {'id': 123},
          }),
          201,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });
    final notifier = OrderCreationNotifier(dio);

    final created = await notifier.create(
      const CreateOrderRequest(
        customerAddressId: 1,
        paymentMethodType: 'payment_gateway',
        paymentMethodCode: 'va_bca',
        customerName: 'John Doe',
        customerPhone: '081234567890',
        shippingCost: 45000,
        items: [CreateOrderItem(productId: 1, quantity: 2)],
      ),
    );

    expect(created, 123);
    expect(requestPath, '/orders');
    expect(requestBody, {
      'customer_address_id': 1,
      'payment_method_type': 'payment_gateway',
      'payment_method_code': 'va_bca',
      'customer_name': 'John Doe',
      'customer_phone': '081234567890',
      'shipping_cost': 45000,
      'voucher_discount_amount': 0,
      'point_discount_amount': 0,
      'points_redeemed': 0,
      'items': [
        {'product_id': 1, 'product_variant_id': null, 'qty': 2},
      ],
    });
  });
}

class _StaticAdapter implements HttpClientAdapter {
  _StaticAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}
