enum OrderStatus { pending, processing, delivered, finished, cancelled }

class OrderItem {
  final int productId;
  final String productName;
  final String brand;
  final String imageUrl;
  final int price;
  final int quantity;
  final int subtotal;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.brand,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: _toInt(json['product_id']) ?? 0,
      productName:
          json['product_name_snapshot']?.toString() ??
          json['product_name']?.toString() ??
          '',
      brand: json['brand']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      price: _toInt(json['unit_price']) ?? _toInt(json['price']) ?? 0,
      quantity: _toInt(json['qty']) ?? _toInt(json['quantity']) ?? 0,
      subtotal: _toInt(json['line_total']) ?? _toInt(json['subtotal']) ?? 0,
    );
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class MerchantOrderSummary {
  final int id;
  final String merchantOrderNumber;
  final String status;
  final String merchantName;
  final int subtotal;
  final int shippingCost;

  const MerchantOrderSummary({
    required this.id,
    required this.merchantOrderNumber,
    required this.status,
    required this.merchantName,
    required this.subtotal,
    required this.shippingCost,
  });

  factory MerchantOrderSummary.fromJson(Map<String, dynamic> json) {
    final merchant = json['merchant'];
    final merchantMap = merchant is Map
        ? Map<String, dynamic>.from(merchant)
        : const <String, dynamic>{};

    return MerchantOrderSummary(
      id: _toInt(json['id']) ?? 0,
      merchantOrderNumber: json['merchant_order_number']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      merchantName: merchantMap['shop_name']?.toString() ?? '',
      subtotal: _toInt(json['subtotal']) ?? 0,
      shippingCost: _toInt(json['shipping_cost']) ?? 0,
    );
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class OrderModel {
  final int id;
  final int? paymentId;
  final String orderNumber;
  final OrderStatus status;
  final List<OrderItem> items;
  final List<MerchantOrderSummary> merchantOrders;
  final int subtotal;
  final int shippingCost;
  final int adminFee;
  final int discount;
  final int total;
  final String paymentMethod;
  final String? paymentVaNumber;
  final String shippingAddress;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;

  const OrderModel({
    required this.id,
    this.paymentId,
    required this.orderNumber,
    required this.status,
    required this.items,
    required this.merchantOrders,
    required this.subtotal,
    required this.shippingCost,
    required this.adminFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    this.paymentVaNumber,
    required this.shippingAddress,
    required this.createdAt,
    this.paidAt,
    this.shippedAt,
    this.deliveredAt,
  });

  String get statusLabel {
    switch (status) {
      case OrderStatus.pending:
        return 'Menunggu Pembayaran';
      case OrderStatus.processing:
        return 'Diproses';
      case OrderStatus.delivered:
        return 'Dalam Pengiriman';
      case OrderStatus.finished:
        return 'Selesai';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final address = json['customer_address'];
    final addressMap = address is Map
        ? Map<String, dynamic>.from(address)
        : const <String, dynamic>{};
    final rawMerchantOrders = json['merchant_orders'];
    final rawPayments = json['payments'];
    Map<String, dynamic>? payment;
    if (rawPayments is List) {
      for (final item in rawPayments) {
        if (item is Map) {
          payment = Map<String, dynamic>.from(item);
          break;
        }
      }
    }
    final paymentMap = payment ?? const <String, dynamic>{};
    final rawItems = json['items'];

    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) => OrderItem.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : <OrderItem>[];
    final merchantOrders = rawMerchantOrders is List
        ? rawMerchantOrders
              .whereType<Map>()
              .map(
                (item) => MerchantOrderSummary.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <MerchantOrderSummary>[];

    final voucher = _toInt(json['voucher_discount_amount']) ?? 0;
    final pointDiscount = _toInt(json['point_discount_amount']) ?? 0;

    return OrderModel(
      id: _toInt(json['id']) ?? 0,
      paymentId: _toInt(paymentMap['id']),
      orderNumber: json['order_number']?.toString() ?? '',
      status: _statusFromApi(json['status']?.toString()),
      items: items,
      merchantOrders: merchantOrders,
      subtotal: _toInt(json['subtotal']) ?? 0,
      shippingCost: _toInt(json['shipping_cost']) ?? 0,
      adminFee: 0,
      discount: voucher + pointDiscount,
      total: _toInt(json['grand_total']) ?? 0,
      paymentMethod: _paymentMethodName(paymentMap),
      paymentVaNumber: paymentMap['va_number']?.toString(),
      shippingAddress: addressMap['address_detail']?.toString() ?? '',
      createdAt:
          _toDateTime(json['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      paidAt: _toDateTime(json['paid_at']),
      shippedAt: _toDateTime(json['shipped_at']),
      deliveredAt: _toDateTime(json['completed_at']),
    );
  }

  static OrderStatus _statusFromApi(String? status) {
    switch (status) {
      case 'pending_payment':
      case 'pending':
        return OrderStatus.pending;
      case 'processing':
        return OrderStatus.processing;
      case 'shipped':
      case 'delivered':
      case 'in_transit':
        return OrderStatus.delivered;
      case 'completed':
      case 'finished':
        return OrderStatus.finished;
      case 'cancelled':
      case 'failed':
      case 'expired':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  static String _paymentMethodName(Map<String, dynamic> payment) {
    final channel = (payment['bank_name'] ?? payment['payment_channel'])
        ?.toString()
        .trim();
    final type = payment['payment_type']?.toString();
    if (type == 'bank_transfer' && channel != null && channel.isNotEmpty) {
      return '${channel.toUpperCase()} Virtual Account';
    }
    if (type == 'qris') return 'QRIS';
    if (channel != null && channel.isNotEmpty) return channel;
    return type?.isNotEmpty == true ? type! : 'Belum dipilih';
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static DateTime? _toDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
