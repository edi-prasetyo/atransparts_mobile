import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/modules/payment/controllers/payment_controller.dart';
import 'package:atransparts/modules/payment/models/order_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
