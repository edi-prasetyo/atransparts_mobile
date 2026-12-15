import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class PaymentMethod {
  final String id;
  final String? code;
  final String name;
  final String? bank;
  final String? type;
  final String? typeLabel;
  final String? provider;
  final String? logoUrl;
  final String description;
  final int adminFee;
  final int duration;
  final bool isActive;
  final int sortOrder;
  final IconData icon;
  final Color color;
  final String? vaPrefix;

  const PaymentMethod({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    this.code,
    this.bank,
    this.type,
    this.typeLabel,
    this.provider,
    this.logoUrl,
    this.adminFee = 0,
    this.duration = 15,
    this.isActive = true,
    this.sortOrder = 0,
    this.vaPrefix,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    final code = (json['code'] ?? json['id'] ?? '').toString();
    final type = (json['type'] ?? '').toString();
    final typeLabel = (json['type_label'] ?? json['type_name'] ?? json['label'])
        ?.toString()
        .trim();
    return PaymentMethod(
      id: code,
      code: code,
      name: (json['name'] ?? '').toString(),
      bank: json['bank']?.toString(),
      type: type.isNotEmpty ? type : null,
      typeLabel: typeLabel?.isNotEmpty == true ? typeLabel : null,
      provider: json['provider']?.toString(),
      logoUrl: json['logo_url']?.toString(),
      description: (json['description'] ?? '').toString(),
      adminFee: _toInt(json['admin_fee']) ?? 0,
      duration: _toInt(json['duration']) ?? 15,
      isActive: json['is_active'] == true,
      sortOrder: _toInt(json['sort_order']) ?? 0,
      icon: _iconFor(code, type),
      color: _colorFor(code),
    );
  }

  String get displayTypeLabel {
    final label = typeLabel?.trim();
    if (label != null && label.isNotEmpty) return label;

    final value = type?.trim();
    if (value == null || value.isEmpty) return 'Metode Lainnya';

    return value
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  String get orderPaymentType {
    final value = type?.trim().toLowerCase();
    return value == 'tempo' || value == 'efaktur' ? 'tempo' : 'payment_gateway';
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static IconData _iconFor(String code, String type) {
    switch (type) {
      case 'credit_card':
        return Icons.credit_card_rounded;
      case 'qris':
        return Icons.qr_code_rounded;
      case 'ewallet':
        return Icons.account_balance_wallet_rounded;
      case 'bank_transfer':
        return Icons.account_balance_rounded;
      default:
        return Icons.payment_rounded;
    }
  }

  static Color _colorFor(String code) {
    switch (code) {
      case 'bca_va':
        return const Color(0xFF0060AF);
      case 'mandiri_va':
        return const Color(0xFF003D79);
      case 'bni_va':
        return const Color(0xFF005B9F);
      case 'bri_va':
        return const Color(0xFF00529C);
      case 'permata_va':
        return const Color(0xFF005B9F);
      case 'cimb_va':
        return const Color(0xFF00529C);
      case 'gopay':
        return const Color(0xFF00AED1);
      case 'ovo':
        return const Color(0xFF4C3494);
      case 'dana':
        return const Color(0xFF118EEA);
      case 'credit_card':
        return const Color(0xFF1A1A71);
      case 'qris':
        return const Color(0xFF1FAA6D);
      default:
        return AppColors.primary;
    }
  }
}

class PaymentDetail {
  final int id;
  final int orderId;
  final String orderNumber;
  final String orderStatus;
  final int grandTotal;
  final int shippingCost;
  final int subtotal;
  final String paymentType;
  final String? paymentChannel;
  final int amount;
  final String status;
  final String? checkoutUrl;
  final String? vaNumber;
  final String? bankName;
  final DateTime? expiredAt;
  final DateTime? paidAt;
  final DateTime createdAt;

  PaymentDetail({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.orderStatus,
    required this.grandTotal,
    required this.shippingCost,
    required this.subtotal,
    required this.paymentType,
    this.paymentChannel,
    required this.amount,
    required this.status,
    this.checkoutUrl,
    this.vaNumber,
    this.bankName,
    this.expiredAt,
    this.paidAt,
    required this.createdAt,
  });

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      id: _toInt(json['id']) ?? 0,
      orderId: _toInt(json['order_id']) ?? 0,
      orderNumber: json['order_number']?.toString() ?? '',
      orderStatus: json['order_status']?.toString() ?? '',
      grandTotal: _toInt(json['grand_total']) ?? 0,
      shippingCost: _toInt(json['shipping_cost']) ?? 0,
      subtotal: _toInt(json['subtotal']) ?? 0,
      paymentType: json['payment_type']?.toString() ?? '',
      paymentChannel: json['payment_channel']?.toString(),
      amount: _toInt(json['amount']) ?? 0,
      status: json['status']?.toString() ?? '',
      checkoutUrl: json['checkout_url']?.toString(),
      vaNumber: json['va_number'] as String?,
      bankName: json['bank_name']?.toString(),
      expiredAt: _toDateTime(json['expired_at']),
      paidAt: _toDateTime(json['paid_at']),
      createdAt:
          _toDateTime(json['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  String get paymentMethodName {
    final channel = (bankName ?? paymentChannel)?.trim();
    if (paymentType == 'bank_transfer' &&
        channel != null &&
        channel.isNotEmpty) {
      return '${channel.toUpperCase()} Virtual Account';
    }
    if (paymentType == 'qris') return 'QRIS';
    if (channel != null && channel.isNotEmpty) {
      return channel
          .replaceAll(RegExp(r'[_-]+'), ' ')
          .split(RegExp(r'\s+'))
          .map(
            (word) =>
                '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
          )
          .join(' ');
    }
    return paymentType.isEmpty ? 'Metode Pembayaran' : paymentType;
  }

  bool get isVirtualAccount =>
      paymentType == 'bank_transfer' && vaNumber?.isNotEmpty == true;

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

const PaymentMethod efakturPaymentMethod = PaymentMethod(
  id: 'efaktur',
  code: 'efaktur',
  name: 'Efaktur (Tempo)',
  description: 'Pembayaran tempo dengan faktur pajak untuk distributor',
  type: 'efaktur',
  icon: Icons.request_quote_rounded,
  color: Color(0xFF2E7D32),
);

const List<PaymentMethod> availablePaymentMethods = [
  PaymentMethod(
    id: 'bca_va',
    code: 'bca_va',
    name: 'BCA Virtual Account',
    description: 'Pembayaran melalui Virtual Account BCA',
    type: 'bank_transfer',
    bank: 'bca',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF0060AF),
    vaPrefix: '3901',
  ),
  PaymentMethod(
    id: 'mandiri_va',
    code: 'mandiri_va',
    name: 'Mandiri Virtual Account',
    description: 'Pembayaran melalui Virtual Account Mandiri',
    type: 'bank_transfer',
    bank: 'mandiri',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF003D79),
    vaPrefix: '8950',
  ),
  PaymentMethod(
    id: 'bni_va',
    code: 'bni_va',
    name: 'BNI Virtual Account',
    description: 'Pembayaran melalui Virtual Account BNI',
    type: 'bank_transfer',
    bank: 'bni',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF005B9F),
    vaPrefix: '8808',
  ),
  PaymentMethod(
    id: 'bri_va',
    code: 'bri_va',
    name: 'BRI Virtual Account',
    description: 'Pembayaran melalui Virtual Account BRI',
    type: 'bank_transfer',
    bank: 'bri',
    icon: Icons.account_balance_rounded,
    color: Color(0xFF00529C),
    vaPrefix: '8810',
  ),
  PaymentMethod(
    id: 'gopay',
    code: 'gopay',
    name: 'GoPay',
    description: 'Pembayaran melalui GoPay',
    type: 'ewallet',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF00AED1),
  ),
  PaymentMethod(
    id: 'ovo',
    code: 'ovo',
    name: 'OVO',
    description: 'Pembayaran melalui OVO',
    type: 'ewallet',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF4C3494),
  ),
  PaymentMethod(
    id: 'dana',
    code: 'dana',
    name: 'DANA',
    description: 'Pembayaran melalui DANA',
    type: 'ewallet',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF118EEA),
  ),
  PaymentMethod(
    id: 'credit_card',
    code: 'credit_card',
    name: 'Kartu Kredit',
    description: 'Visa, Mastercard, JCB',
    type: 'credit_card',
    icon: Icons.credit_card_rounded,
    color: Color(0xFF1A1A71),
  ),
];
