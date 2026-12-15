import 'package:atransparts/modules/payment/models/payment_model.dart';
import 'package:atransparts/modules/payment/models/order_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses type label supplied by backend', () {
    final method = PaymentMethod.fromJson({
      'id': 'custom',
      'name': 'Custom payment',
      'type': 'custom_type',
      'type_label': 'Pembayaran Khusus',
      'is_active': true,
    });

    expect(method.displayTypeLabel, 'Pembayaran Khusus');
  });

  test('humanizes unknown backend type without hardcoded mapping', () {
    final method = PaymentMethod.fromJson({
      'id': 'new_payment',
      'name': 'New payment',
      'type': 'pay_later',
      'is_active': true,
    });

    expect(method.displayTypeLabel, 'Pay Later');
  });

  test('maps payment method category to order API type', () {
    final gateway = PaymentMethod.fromJson({
      'id': 'va_bca',
      'name': 'BCA Virtual Account',
      'type': 'bank_transfer',
      'is_active': true,
    });
    final tempo = PaymentMethod.fromJson({
      'id': 'efaktur',
      'name': 'Efaktur',
      'type': 'tempo',
      'is_active': true,
    });

    expect(gateway.orderPaymentType, 'payment_gateway');
    expect(tempo.orderPaymentType, 'tempo');
  });

  test('builds order request payload for server contract', () {
    final request = CreateOrderRequest(
      customerAddressId: 1,
      paymentMethodType: 'payment_gateway',
      paymentMethodCode: 'va_bca',
      customerName: 'John Doe',
      customerPhone: '081234567890',
      shippingCost: 45000,
      items: const [
        CreateOrderItem(productId: 1, quantity: 2),
        CreateOrderItem(productId: 2, quantity: 1),
      ],
    );

    expect(request.toJson(), {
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
        {'product_id': 2, 'product_variant_id': null, 'qty': 1},
      ],
    });
  });

  test('keeps admin fee supplied by backend', () {
    final method = PaymentMethod.fromJson({
      'id': 'va_bca',
      'name': 'BCA Virtual Account',
      'type': 'bank_transfer',
      'admin_fee': 4000,
      'is_active': true,
    });

    expect(method.adminFee, 4000);
  });

  test('parses payment detail returned by server', () {
    final detail = PaymentDetail.fromJson({
      'id': 2,
      'order_id': 7,
      'order_number': 'ORD-20261215-306712',
      'order_status': 'pending_payment',
      'grand_total': 955000,
      'shipping_cost': 20000,
      'subtotal': 935000,
      'payment_type': 'bank_transfer',
      'payment_channel': 'bca',
      'amount': 955000,
      'status': 'pending',
      'checkout_url': null,
      'va_number': '67906034906646819461677',
      'bank_name': 'bca',
      'expired_at': '2026-12-16T17:32:33.000000Z',
      'paid_at': null,
      'created_at': '2026-12-15T17:32:33.000000Z',
    });

    expect(detail.id, 2);
    expect(detail.isVirtualAccount, isTrue);
    expect(detail.paymentMethodName, 'BCA Virtual Account');
    expect(detail.grandTotal, 955000);
    expect(detail.vaNumber, '67906034906646819461677');
  });
}
