import 'package:atransparts/modules/orders/models/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses paginated order response fields', () {
    final order = OrderModel.fromJson({
      'id': 7,
      'order_number': 'ORD-20261215-306712',
      'status': 'pending_payment',
      'subtotal': 935000,
      'voucher_discount_amount': 0,
      'point_discount_amount': 0,
      'shipping_cost': 20000,
      'grand_total': 955000,
      'created_at': '2026-12-15T17:32:33.000000Z',
      'paid_at': null,
      'customer_address': {'address_detail': 'Jl. graha'},
      'merchant_orders': [
        {
          'id': 7,
          'merchant_order_number': 'SUB-20261215-306712-M1-1',
          'status': 'pending_payment',
          'subtotal': 935000,
          'shipping_cost': 20000,
          'merchant': {'shop_name': 'Atrans Autoparts'},
        },
      ],
      'payments': [
        {
          'id': 2,
          'payment_type': 'bank_transfer',
          'payment_channel': 'bca',
          'bank_name': 'bca',
          'va_number': '67906034906646819461677',
        },
      ],
    });

    expect(order.id, 7);
    expect(order.paymentId, 2);
    expect(order.status, OrderStatus.pending);
    expect(order.total, 955000);
    expect(order.paymentMethod, 'BCA Virtual Account');
    expect(order.paymentVaNumber, '67906034906646819461677');
    expect(order.shippingAddress, 'Jl. graha');
    expect(order.merchantOrders.single.merchantName, 'Atrans Autoparts');
  });

  test('maps completed order to finished tab', () {
    final order = OrderModel.fromJson({
      'id': 1,
      'order_number': 'ORD-20261127-0001',
      'status': 'completed',
      'subtotal': 210000,
      'shipping_cost': 18000,
      'grand_total': 203000,
      'created_at': '2026-12-12T16:47:06.000000Z',
      'customer_address': {'address_detail': 'Jl. Fatmawati'},
      'merchant_orders': [],
      'payments': [],
    });

    expect(order.status, OrderStatus.finished);
  });

  test('maps processing order to the processing status', () {
    final order = OrderModel.fromJson({
      'id': 8,
      'order_number': 'ORD-20261217-0008',
      'status': 'processing',
      'subtotal': 100000,
      'shipping_cost': 10000,
      'grand_total': 110000,
      'created_at': '2026-12-17T01:00:00.000000Z',
      'customer_address': {'address_detail': 'Jl. Raya'},
      'merchant_orders': [],
      'payments': [
        {'id': 9, 'status': 'paid'},
      ],
    });

    expect(order.status, OrderStatus.processing);
    expect(order.statusLabel, 'Diproses');
  });
}
