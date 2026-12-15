class CreateOrderRequest {
  final int customerAddressId;
  final String paymentMethodType;
  final String? paymentMethodCode;
  final String customerName;
  final String customerPhone;
  final int shippingCost;
  final int voucherDiscountAmount;
  final int pointDiscountAmount;
  final int pointsRedeemed;
  final List<CreateOrderItem> items;

  const CreateOrderRequest({
    required this.customerAddressId,
    required this.paymentMethodType,
    this.paymentMethodCode,
    required this.customerName,
    required this.customerPhone,
    required this.shippingCost,
    this.voucherDiscountAmount = 0,
    this.pointDiscountAmount = 0,
    this.pointsRedeemed = 0,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'customer_address_id': customerAddressId,
      'payment_method_type': paymentMethodType,
      if (paymentMethodCode != null && paymentMethodCode!.isNotEmpty)
        'payment_method_code': paymentMethodCode,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'shipping_cost': shippingCost,
      'voucher_discount_amount': voucherDiscountAmount,
      'point_discount_amount': pointDiscountAmount,
      'points_redeemed': pointsRedeemed,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class CreateOrderItem {
  final int productId;
  final int quantity;

  const CreateOrderItem({required this.productId, required this.quantity});

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_variant_id': null,
      'qty': quantity,
    };
  }
}
