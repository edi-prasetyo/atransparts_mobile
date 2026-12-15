import '../../products/models/product_model.dart';

class CartItem {
  final String key;
  final ProductModel product;
  final int quantity;
  final int? variantId;
  final List<String>? options;
  final int? serverSubtotal;

  const CartItem({
    required this.key,
    required this.product,
    required this.quantity,
    this.variantId,
    this.options,
    this.serverSubtotal,
  });

  int get subtotal => serverSubtotal ?? product.price * quantity;

  CartItem copyWith({
    int? quantity,
    int? variantId,
    List<String>? options,
  }) {
    return CartItem(
      key: key,
      product: product,
      quantity: quantity ?? this.quantity,
      variantId: variantId ?? this.variantId,
      options: options ?? this.options,
      serverSubtotal: null,
    );
  }

  Map<String, dynamic> toGuestJson() => {
    'product_id': product.id,
    'qty': quantity,
    if (variantId != null) 'product_variant_id': variantId,
    if (options != null) 'options': options,
    'local_key': key,
    'product': product.toJson(),
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final sparepart =
        _asMap(json['sparepart']) ?? _asMap(json['product']) ?? json;
    final id = _toInt(json['product_id']) ?? _toInt(sparepart['id']);
    if (id == null) {
      throw const FormatException('Cart item is missing product_id.');
    }

    final quantity = _toInt(json['qty']) ?? _toInt(json['quantity']) ?? 1;
    final subtotal = _toInt(json['subtotal']) ?? _toInt(json['line_total']);
    final unitPrice =
        _toInt(json['price']) ??
        _toInt(json['unit_price']) ??
        _toInt(json['selling_price']);
    final product = _productFromJson(sparepart, id, quantity, subtotal, unitPrice);

    final rawOptions = json['options'];
    final List<String>? parsedOptions;
    if (rawOptions == null) {
      parsedOptions = null;
    } else if (rawOptions is List) {
      parsedOptions = rawOptions.whereType<String>().toList(growable: false);
    } else {
      parsedOptions = null;
    }

    return CartItem(
      key: json['key']?.toString() ?? json['local_key']?.toString() ?? 'db:$id',
      product: product,
      quantity: quantity,
      variantId: _toInt(json['product_variant_id']),
      options: parsedOptions,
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

    final categoryJson = _asMap(json['category']);
    final brandJson = _asMap(json['brand']);
    final images = _asJsonList(json['images'], 'images')
        .map((item) {
          if (item is! Map) return null;
          return ProductImage.fromJson(
            Map<String, dynamic>.from(item),
          );
        })
        .whereType<ProductImage>()
        .toList();
    final prices = [
      ProductPrice(
        id: 1,
        productId: id,
        priceTier: 'general',
        price: price,
        minQty: 1,
      ),
    ];

    return ProductModel(
      id: id,
      merchantId: _toInt(json['merchant_id']) ?? 0,
      productCategoryId: _toInt(json['product_category_id']) ?? 0,
      brandId: _toInt(json['brand_id']) ?? 0,
      sku: json['sku']?.toString() ?? '',
      name: json['name']?.toString() ??
          json['sparepart_name']?.toString() ??
          'Sparepart $id',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString(),
      weightGram: _toInt(json['weight_gram']) ?? 0,
      pointPerItem: _toInt(json['point_per_item']) ?? 0,
      rating: 0,
      sold: 0,
      isActive: true,
      lengthMm: _toInt(json['length_mm']) ?? 0,
      widthMm: _toInt(json['width_mm']) ?? 0,
      heightMm: _toInt(json['height_mm']) ?? 0,
      stockOnHand: _toInt(json['stock_on_hand']) ?? 0,
      minStockAlert: _toInt(json['min_stock_alert']) ?? 0,
      category: categoryJson != null
          ? ProductCategory.fromJson(categoryJson)
          : null,
      brand: brandJson != null ? ProductBrand.fromJson(brandJson) : null,
      merchant: ProductMerchant(
        id: _toInt(json['merchant_id']) ?? 0,
        shopName: json['merchant_name']?.toString() ??
            json['shop_name']?.toString() ??
            '',
        slug: json['merchant_slug']?.toString() ?? '',
      ),
      images: images,
      prices: prices,
      variants: [],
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

  static List<dynamic> _asJsonList(Object? value, String field) {
    if (value == null) return const [];
    if (value is List) return value;
    throw FormatException('Cart item field "$field" must be a list.');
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
