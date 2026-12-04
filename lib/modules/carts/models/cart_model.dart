import '../../products/models/product_model.dart';

class CartItem {
  final String key;
  final ProductModel product;
  final int quantity;
  final int? vehicleModelId;
  final int? serverSubtotal;

  const CartItem({
    required this.key,
    required this.product,
    required this.quantity,
    this.vehicleModelId,
    this.serverSubtotal,
  });

  int get subtotal => serverSubtotal ?? product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      key: key,
      product: product,
      quantity: quantity ?? this.quantity,
      vehicleModelId: vehicleModelId,
      serverSubtotal: null,
    );
  }

  Map<String, dynamic> toGuestJson() => {
    'sparepart_id': product.id,
    'qty': quantity,
    'vehicle_model_id': vehicleModelId,
    'local_key': key,
    'product': product.toJson(),
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final sparepart =
        _asMap(json['sparepart']) ?? _asMap(json['product']) ?? json;
    final id = _toInt(json['sparepart_id']) ?? _toInt(sparepart['id']);
    if (id == null) {
      throw const FormatException('Cart item is missing sparepart_id.');
    }

    final quantity = _toInt(json['qty']) ?? _toInt(json['quantity']) ?? 1;
    final subtotal = _toInt(json['subtotal']) ?? _toInt(json['line_total']);
    final unitPrice =
        _toInt(json['price']) ??
        _toInt(json['unit_price']) ??
        _toInt(json['selling_price']);
    final product = _productFromJson(sparepart, id, quantity, subtotal, unitPrice);

    return CartItem(
      key: json['key']?.toString() ?? json['local_key']?.toString() ?? 'db:$id',
      product: product,
      quantity: quantity,
      vehicleModelId: _toInt(json['vehicle_model_id']),
      serverSubtotal: subtotal,
    );
  }

  static ProductModel _productFromJson(
    Map<String, dynamic> json,
    int id,
    int quantity,
    int? subtotal,
    int? unitPrice,
  ) {
    final price =
        unitPrice ??
        _toInt(json['price']) ??
        _toInt(json['unit_price']) ??
        _toInt(json['selling_price']) ??
        (subtotal != null && quantity > 0 ? subtotal ~/ quantity : 0);

    return ProductModel(
      id: id,
      name:
          json['name']?.toString() ??
          json['sparepart_name']?.toString() ??
          'Sparepart $id',
      brand: json['brand_name']?.toString() ?? json['brand']?.toString() ?? '',
      category: json['category_name']?.toString() ?? '',
      price: price,
      rating: 0,
      sold: 0,
      imageUrl: _imageUrl(json),
      description: json['description']?.toString(),
    );
  }

  static String _imageUrl(Map<String, dynamic> json) {
    final value = json['image_url'] ?? json['image'] ?? json['images'];
    if (value is String) return value;
    if (value is List) {
      for (final image in value) {
        if (image is String && image.isNotEmpty) return image;
        final imageMap = _asMap(image);
        final url = imageMap?['url']?.toString();
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return '';
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return value is String ? int.tryParse(value) : null;
  }
}

class CartSnapshot {
  final List<CartItem> items;
  final int count;
  final int subtotal;

  const CartSnapshot({
    required this.items,
    required this.count,
    required this.subtotal,
  });

  factory CartSnapshot.fromApi(Object? response) {
    final root = _asMap(response);
    if (root == null) {
      throw const FormatException('Cart response must be a JSON object.');
    }

    final cart = _asMap(root['data']) ?? root;
    final rawItems = cart['data'] ?? cart['items'];
    if (rawItems is! List) {
      throw const FormatException('Cart response is missing its data list.');
    }
    final items = rawItems
        .map((item) {
          final itemMap = _asMap(item);
          if (itemMap == null) {
            throw const FormatException('Cart data contains an invalid item.');
          }
          return CartItem.fromJson(itemMap);
        })
        .toList(growable: false);

    return CartSnapshot(
      items: items,
      count: _toInt(cart['count']) ?? _countItems(items),
      subtotal: _toInt(cart['subtotal']) ?? _sumSubtotals(items),
    );
  }

  factory CartSnapshot.fromGuestItems(List<CartItem> items) => CartSnapshot(
    items: List.unmodifiable(items),
    count: _countItems(items),
    subtotal: _sumSubtotals(items),
  );

  static int _countItems(List<CartItem> items) =>
      items.fold(0, (total, item) => total + item.quantity);

  static int _sumSubtotals(List<CartItem> items) =>
      items.fold(0, (total, item) => total + item.subtotal);

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static int? _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return value is String ? int.tryParse(value) : null;
  }
}
